"""
Shared beginner-friendly display helpers for dfc-tutorial notebooks.
Import from notebook:
    from scripts.nb_teach_ui import *
"""
from __future__ import annotations

from IPython.display import HTML, Markdown, display
import pandas as pd


def banner(step: str, title: str) -> None:
    """Big section header in the output stream."""
    display(HTML(
        f"""
<div style="margin:14px 0 8px 0;padding:12px 16px;border-left:6px solid #1565C0;
background:linear-gradient(90deg,#E3F2FD 0%,#FFFFFF 70%);border-radius:4px;">
  <div style="font:600 12px/1.2 system-ui,Segoe UI,sans-serif;color:#1565C0;
  letter-spacing:.04em;text-transform:uppercase;">{step}</div>
  <div style="font:700 18px/1.3 system-ui,Segoe UI,sans-serif;color:#0D47A1;margin-top:4px;">
  {title}</div>
</div>
"""
    ))


def ok(msg: str) -> None:
    display(HTML(
        f'<div style="margin:4px 0;padding:8px 12px;background:#E8F5E9;border-radius:4px;'
        f'font:14px/1.45 system-ui,Segoe UI,sans-serif;color:#1B5E20;">'
        f'<b>✓ OK</b> — {msg}</div>'
    ))


def note(msg: str) -> None:
    display(HTML(
        f'<div style="margin:4px 0;padding:8px 12px;background:#FFF8E1;border-radius:4px;'
        f'font:14px/1.45 system-ui,Segoe UI,sans-serif;color:#E65100;">'
        f'<b>ℹ Note</b> — {msg}</div>'
    ))


def warn(msg: str) -> None:
    display(HTML(
        f'<div style="margin:4px 0;padding:8px 12px;background:#FFEBEE;border-radius:4px;'
        f'font:14px/1.45 system-ui,Segoe UI,sans-serif;color:#B71C1C;">'
        f'<b>! Check</b> — {msg}</div>'
    ))


def takeaway(title: str, bullets: list[str]) -> None:
    lis = "".join(f"<li style='margin:4px 0;'>{b}</li>" for b in bullets)
    display(HTML(
        f"""
<div style="margin:12px 0;padding:12px 16px;background:#F3E5F5;border-radius:6px;
border:1px solid #CE93D8;">
  <div style="font:700 15px system-ui,Segoe UI,sans-serif;color:#6A1B9A;margin-bottom:6px;">
  ★ What to remember — {title}</div>
  <ul style="margin:0;padding-left:20px;font:14px/1.5 system-ui,Segoe UI,sans-serif;color:#4A148C;">
  {lis}</ul>
</div>
"""
    ))


def kv(pairs: list[tuple[str, object]], title: str | None = None) -> None:
    """Key–value summary card."""
    rows = ""
    for k, v in pairs:
        rows += (
            f"<tr><td style='padding:6px 12px;font-weight:600;color:#37474F;white-space:nowrap;'>{k}</td>"
            f"<td style='padding:6px 12px;font-family:ui-monospace,Consolas,monospace;color:#0D47A1;'>{v}</td></tr>"
        )
    head = (
        f"<div style='font:700 14px system-ui,Segoe UI,sans-serif;color:#263238;"
        f"margin-bottom:6px;'>{title}</div>"
        if title
        else ""
    )
    display(HTML(
        f"""
<div style="margin:8px 0;padding:10px 12px;background:#FAFAFA;border:1px solid #E0E0E0;border-radius:6px;">
{head}
<table style="border-collapse:collapse;font:14px/1.4 system-ui,Segoe UI,sans-serif;width:100%;">
{rows}
</table>
</div>
"""
    ))


def show_df(
    df: pd.DataFrame,
    title: str | None = None,
    max_rows: int = 8,
    caption: str | None = None,
) -> None:
    """Pretty table with optional title and row cap."""
    if title:
        display(Markdown(f"**{title}**"))
    view = df.head(max_rows)
    try:
        sty = (
            view.style
            .hide(axis="index")
            .set_table_styles(
                [
                    {"selector": "th", "props": [
                        ("background", "#1565C0"), ("color", "white"),
                        ("font", "600 12px system-ui,Segoe UI,sans-serif"),
                        ("padding", "8px 10px"), ("text-align", "left"),
                    ]},
                    {"selector": "td", "props": [
                        ("font", "13px/1.35 ui-monospace,Consolas,monospace"),
                        ("padding", "6px 10px"), ("border-bottom", "1px solid #EEE"),
                    ]},
                    {"selector": "tr:nth-child(even)", "props": [("background", "#F5F9FF")]},
                ]
            )
            .format(precision=4)
        )
        display(sty)
    except Exception:
        display(view)
    extra = ""
    if len(df) > max_rows:
        extra = f" Showing {max_rows} of {len(df)} rows."
    if caption or extra:
        display(HTML(
            f"<div style='font:12px system-ui,Segoe UI,sans-serif;color:#607D8B;margin:2px 0 10px 0;'>"
            f"{caption or ''}{extra}</div>"
        ))


def progress(i: int, n: int, label: str = "") -> None:
    """Lightweight text progress (prints every ~10% or first/last)."""
    if n <= 0:
        return
    step = max(1, n // 10)
    if i == 1 or i == n or (i % step == 0):
        pct = 100.0 * i / n
        bar_n = int(pct // 5)
        bar = "█" * bar_n + "░" * (20 - bar_n)
        print(f"  [{bar}] {i}/{n} ({pct:5.1f}%) {label}")


def checklist(items: list[tuple[bool, str]]) -> None:
    """Pass/fail checklist at end of a notebook."""
    rows = ""
    for passed, text in items:
        if passed:
            badge = "<span style='color:#2E7D32;font-weight:700;'>PASS</span>"
            bg = "#E8F5E9"
        else:
            badge = "<span style='color:#C62828;font-weight:700;'>FAIL</span>"
            bg = "#FFEBEE"
        rows += (
            f"<tr style='background:{bg};'>"
            f"<td style='padding:8px 12px;width:72px;'>{badge}</td>"
            f"<td style='padding:8px 12px;font:14px system-ui,Segoe UI,sans-serif;'>{text}</td>"
            f"</tr>"
        )
    display(HTML(
        f"""
<div style="margin:14px 0;border:1px solid #BDBDBD;border-radius:6px;overflow:hidden;">
  <div style="padding:10px 14px;background:#37474F;color:white;
  font:700 14px system-ui,Segoe UI,sans-serif;">End-of-notebook checklist</div>
  <table style="border-collapse:collapse;width:100%;">{rows}</table>
</div>
"""
    ))


def fig_caption(text: str) -> None:
    display(HTML(
        f"<div style='font:13px/1.45 system-ui,Segoe UI,sans-serif;color:#455A64;"
        f"margin:4px 0 14px 0;padding:8px 12px;background:#ECEFF1;border-radius:4px;'>"
        f"<b>Figure note.</b> {text}</div>"
    ))
