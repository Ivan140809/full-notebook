///|
pub let palette : Array[(String, String)] = [
  ("Azul", "#3366ff"),
  ("Verde", "#2e9e5b"),
  ("Amarillo", "#e0a800"),
  ("Naranja", "#e8702a"),
  ("Rojo", "#d64545"),
  ("Rosa", "#d6459b"),
  ("Morado", "#8250df"),
  ("Gris", "#6b7280"),
]

///|
pub fn is_custom_color(color : String) -> Bool {
  !palette.iter().any(entry => entry.1 == color)
}

///|
pub fn color_picker(
  current : String,
  on_pick : (String) -> @cmd.Cmd,
) -> @html.Html {
  let custom = is_custom_color(current)
  @html.div(
    class="swatches",
    attrs=@html.Attrs::build().role("group").aria_label("Color"),
    [
      ..palette.map(entry => {
        let (name, color) = entry
        let selected = color == current
        @html.button(
          class=if selected { "swatch swatch-selected" } else { "swatch" },
          type_="button",
          title=name,
          style=["background: \{color}"],
          on_click=on_pick(color),
          attrs=@html.Attrs::build()
            .aria_label(name)
            .aria_pressed(selected.to_string()),
          "",
        )
      }),
      more_colors(current, custom, on_pick),
    ],
  )
}

///|
fn more_colors(
  current : String,
  custom : Bool,
  on_pick : (String) -> @cmd.Cmd,
) -> @html.Html {
  @html.label(
    class=if custom {
      "swatch swatch-more swatch-selected"
    } else {
      "swatch swatch-more"
    },
    title="Más colores",
    style=if custom { ["background: \{current}"] } else { [] },
    [
      more_icon(),
      @html.input(
        input_type=Color,
        value=current,
        on_input=value => on_pick(value),
        attrs=@html.Attrs::build().aria_label("Más colores"),
      ),
    ],
  )
}
