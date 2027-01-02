///|
/// El CSS muestra el sol o la luna según el modo activo.
pub fn theme_toggle() -> @html.Html {
  @html.button(
    class="button button-icon theme-toggle",
    type_="button",
    title="Modo claro u oscuro",
    on_click=@effects.toggle_theme(),
    attrs=@html.Attrs::build().aria_label("Cambiar entre modo claro y oscuro"),
    [
      @html.span(class="theme-sun", sun_icon()),
      @html.span(class="theme-moon", moon_icon()),
    ],
  )
}
