#!/usr/bin/env python3
"""Open every lesson that the Dojo site leads to in headless Chrome, and check what learners get.

It starts at index.html and follows the links between lessons. For each lesson it checks that
the page loads, that links to other lessons, to parts of a lesson and to files lead somewhere,
that no answer is ticked in advance, and that each quiz question lets the learner pick first.

Usage: scripts/check-lesson-pages.py     (needs Chrome, and the network for the Markdown library)
Env: CHROME (default google-chrome)
Exit: 0 = all lessons are fine, 1 = something is broken, and it says what.
"""

import functools
import http.server
import os
import re
import subprocess
import sys
import threading
from concurrent.futures import ThreadPoolExecutor
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import unquote

ROOT = Path(__file__).resolve().parent.parent
CHROME = os.environ.get("CHROME", "google-chrome")
GITHUB = re.compile(
    r"https://github\.com/uFawkes/uFawkesDojo/(?:blob|tree)/main/([^#]*)"
)
LESSON = re.compile(r"lesson\.html\?src=([^#\"]+)(?:#(.*))?$")


class Page(HTMLParser):
    """The links, names and quiz inputs in one rendered page."""

    def __init__(self, html):
        super().__init__()
        self.links, self.ids, self.questions, self.ticked, self.has_title = (
            [],
            set(),
            set(),
            0,
            False,
        )
        self.feed(html)

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        self.has_title |= tag == "h1"
        if attrs.get("id"):
            self.ids.add(attrs["id"])
        if tag == "a" and attrs.get("href"):
            self.links.append(attrs["href"])
        if tag == "input":
            self.ticked += "checked" in attrs
            if attrs.get("type") == "radio":
                self.questions.add(attrs["name"])


class Quiet(http.server.SimpleHTTPRequestHandler):
    """A file server that doesn't log each request."""

    def log_message(self, *_args):
        pass


def render(address, src):
    """The page for one lesson, after its script has run."""
    command = [
        CHROME,
        "--headless=new",
        "--disable-gpu",
        "--no-sandbox",
        "--virtual-time-budget=10000",
    ]
    done = subprocess.run(
        [*command, "--dump-dom", f"{address}/lesson.html?src={src}"],
        capture_output=True,
        text=True,
        timeout=90,
        check=True,
    )
    return Page(done.stdout)


def main():
    server = http.server.ThreadingHTTPServer(
        ("127.0.0.1", 0), functools.partial(Quiet, directory=ROOT)
    )
    threading.Thread(target=server.serve_forever, daemon=True).start()
    address = f"http://127.0.0.1:{server.server_port}"

    pages, problems = {}, []
    todo = set(
        re.findall(r"lesson\.html\?src=([^\"#]+)", (ROOT / "index.html").read_text())
    )
    while todo:
        missing = {src for src in todo if not (ROOT / unquote(src)).is_file()}
        problems += [
            f"a link leads to {src}, which doesn't exist" for src in sorted(missing)
        ]
        new = sorted(todo - missing)
        with ThreadPoolExecutor(4) as pool:
            pages.update(
                zip(new, pool.map(lambda src: render(address, src), new), strict=True)
            )
        found = {
            m[1]
            for src in new
            for link in pages[src].links
            if (m := LESSON.search(link))
        }
        todo = found - pages.keys() - missing

    for src, page in sorted(pages.items()):
        if not page.has_title:
            problems.append(f"{src} didn't load")
            continue
        for link in page.links:
            lesson, file = LESSON.search(link), GITHUB.match(link)
            target = lesson[1] if lesson else src if link.startswith("#") else None
            part = lesson[2] if lesson else link[1:]
            if target in pages and part and unquote(part) not in pages[target].ids:
                problems.append(f"{src}: no heading '{part}' in {target}")
            if file and not (ROOT / unquote(file[1])).exists():
                problems.append(f"{src}: {file[1]} doesn't exist")
            if not re.match(r"([a-z]+:|#|index\.html|lesson\.html)", link):
                problems.append(f"{src}: {link} leads out of the lesson page")
        if page.ticked:
            problems.append(
                f"{src}: {page.ticked} answers are ticked before the learner picks one"
            )
        answers = len(
            re.findall(
                r"^\*\*Answer: [A-F]\*\*$",
                (ROOT / unquote(src)).read_text(),
                re.MULTILINE,
            )
        )
        if len(page.questions) != answers:
            problems.append(
                f"{src}: {answers} answers, but {len(page.questions)} questions to pick from"
            )

    questions = sum(len(page.questions) for page in pages.values())
    print(
        f"{len(pages)} lessons, {sum(len(p.links) for p in pages.values())} links, {questions} quiz questions"
    )
    for problem in problems:
        print(f"FAIL {problem}", file=sys.stderr)
    print(f"{len(problems)} problems")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
