///|
/// more options of colors
pub fn more_icon() -> @html.Html {
  icon([
    @svg.circle(cx=5, cy=12, r=2, fill="currentColor"),
    @svg.circle(cx=12, cy=12, r=2, fill="currentColor"),
    @svg.circle(cx=19, cy=12, r=2, fill="currentColor"),
  ])
}

///|
pub fn close_icon() -> @html.Html {
  icon([
    @svg.path(
      d="M6 6 L18 18 M18 6 L6 18",
      fill="none",
      stroke="currentColor",
      stroke_width=2,
    ),
  ])
}

///|
pub fn back_icon() -> @html.Html {
  icon([
    @svg.path(
      d="M15 5 L8 12 L15 19",
      fill="none",
      stroke="currentColor",
      stroke_width=2,
    ),
  ])
}

///|
pub fn plus_icon() -> @html.Html {
  icon([
    @svg.path(
      d="M12 4 L12 20 M4 12 L20 12",
      fill="none",
      stroke="currentColor",
      stroke_width=2,
    ),
  ])
}

///|
fn icon(shapes : Array[@svg.Svg]) -> @html.Html {
  @svg.svg(class="icon", view_box="0 0 24 24", shapes)
}

///|
pub fn sun_icon() -> @html.Html {
  icon([
    @svg.circle(cx=12, cy=12, r=4, fill="currentColor"),
    @svg.path(
      d="M12 2 V5 M12 19 V22 M2 12 H5 M19 12 H22 M5 5 L7 7 M17 17 L19 19 M5 19 L7 17 M17 7 L19 5",
      fill="none",
      stroke="currentColor",
      stroke_width=2,
    ),
  ])
}

///|
pub fn moon_icon() -> @html.Html {
  icon([
    @svg.path(
      d="M20 14 A8.5 8.5 0 1 1 10 4 A7 7 0 0 0 20 14 Z",
      fill="currentColor",
    ),
  ])
}
