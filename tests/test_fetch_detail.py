import asyncio
import sys
import unittest
from pathlib import Path

import httpx

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
from fetch_data import fetch_course_detail, parse_course_detail  # noqa: E402

FIXTURES = Path(__file__).parent / "fixtures"


def page(serial_no: str) -> bytes:
    # Real NCU pages: 09052 has no syllabus, 11001 has one.
    return (FIXTURES / f"detail_{serial_no}.html").read_bytes()


class FakeClient:
    def __init__(self, status: int, content: bytes = b""):
        self.status, self.content = status, content

    async def get(self, url, **kwargs):
        return httpx.Response(self.status, content=self.content)


def fetch(client, serial_no):
    return asyncio.run(fetch_course_detail(client, serial_no, asyncio.Semaphore(1)))


class FetchCourseDetailTest(unittest.TestCase):
    def test_course_without_syllabus_gives_empty_sections(self):
        detail = fetch(FakeClient(200, page("09052")), "09052")
        self.assertEqual(detail, {
            "objectives": None, "content": None, "books": None,
            "teaching_method": None, "grading_policy": None,
            "distribution_conditions": [],
        })

    def test_course_with_syllabus_is_parsed(self):
        detail = parse_course_detail(page("11001"))
        self.assertTrue(detail["objectives"])
        self.assertIsInstance(detail["distribution_conditions"][0]["priority"], int)

    def test_http_error_is_a_failed_fetch(self):
        self.assertIsNone(fetch(FakeClient(500), "09052"))

    def test_page_that_does_not_show_the_course_is_a_failed_fetch(self):
        self.assertIsNone(fetch(FakeClient(200, page("09052")), "99999"))

    def test_non_numeric_priority_is_null(self):
        html = page("11001").replace(b"<font size='2'>1 ", b"<font size='2'>- ", 1)
        priorities = [c["priority"] for c in parse_course_detail(html)["distribution_conditions"]]
        self.assertIn(None, priorities)


if __name__ == "__main__":
    unittest.main()
