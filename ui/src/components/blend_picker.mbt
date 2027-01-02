///|
/// Mezclas de dos colores para los calendarios.
pub let blends : Array[(String, String, String)] = [
  ("Aurora", "#8b5cf6", "#2dd4bf"),
  ("Atardecer", "#ff8a5c", "#c13cc7"),
  ("Laguna", "#0ea5b7", "#a3e635"),
  ("Ciruela", "#5b21b6", "#f472b6"),
  ("Brasa", "#b91c5c", "#fbbf24"),
  ("Medianoche", "#1e3a8a", "#a78bfa"),
  ("Durazno", "#fb7185", "#fde68a"),
  ("Bosque", "#14532d", "#5eead4"),
]

///|
/// Variables de estilo con las que se dibuja una mezcla.
pub fn blend_style(color : String, color_end : String) -> Array[String] {
  ["--tone: \{color}", "--tone-end: \{color_end}"]
}

///|
/// Mezclas listas para usar y, debajo, los dos colores para crear una propia.
pub fn blend_picker(
  color : String,
  color_end : String,
  on_pick : (String, String) -> @cmd.Cmd,
) -> @html.Html {
  @html.div(
    class="blend",
    attrs=@html.Attrs::build().role("group").aria_label("Colores"),
    [
      @html.div(
        class="swatches",
        blends.map(entry => {
          let (name, start, end) = entry
          let selected = start == color && end == color_end
          @html.button(
            class=if selected {
              "swatch swatch-blend swatch-selected"
            } else {
              "swatch swatch-blend"
            },
            type_="button",
            title=name,
            style=blend_style(start, end),
            on_click=on_pick(start, end),
            attrs=@html.Attrs::build()
              .aria_label(name)
              .aria_pressed(selected.to_string()),
            "",
          )
        }),
      ),
      @html.div(class="blend-mix", style=blend_style(color, color_end), [
        well("Primer color", color, value => on_pick(value, color_end)),
        @html.span("Tu propia mezcla"),
        well("Segundo color", color_end, value => on_pick(color, value)),
      ]),
    ],
  )
}

///|
fn well(
  name : String,
  color : String,
  on_pick : (String) -> @cmd.Cmd,
) -> @html.Html {
  @html.label(
    class="swatch swatch-more",
    title=name,
    style=["background: \{color}"],
    [
      more_icon(),
      @html.input(
        input_type=Color,
        value=color,
        on_input=on_pick,
        attrs=@html.Attrs::build().aria_label(name),
      ),
    ],
  )
}
