///|
/// Tres puntos: más opciones.
pub fn more_icon() -> @html.Html {
  icon([
    @svg.circle(cx=5, cy=12, r=2, fill="currentColor"),
    @svg.circle(cx=12, cy=12, r=2, fill="currentColor"),
    @svg.circle(cx=19, cy=12, r=2, fill="currentColor"),
  ])
}

///|
/// Pincel con la punta pintada del color indicado.
pub fn brush_icon(tip : String) -> @html.Html {
  icon([
    @svg.path(
      d="M20 3 L10 12 L13 15 L21 4 Z",
      fill="none",
      stroke="currentColor",
      stroke_width=2,
    ),
    @svg.path(
      d="M9 13 C5 13 6 18 3 19 C7 22 13 20 12 16 Z",
      fill=tip,
      stroke="currentColor",
      stroke_width=2,
    ),
  ])
}

///|
fn icon(shapes : Array[@svg.Svg]) -> @html.Html {
  @svg.svg(class="icon", view_box="0 0 24 24", shapes)
}
