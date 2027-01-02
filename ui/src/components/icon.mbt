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
