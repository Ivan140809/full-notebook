///|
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
pub fn blend_style(color : String, color_end : String) -> Array[String] {
  ["--tone: \{color}", "--tone-end: \{color_end}"]
}

///|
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
      @html.details(class="blend-own", [
        @html.summary(class="blend-mix", style=blend_style(color, color_end), [
          @html.span("Forma tu propia mezcla"),
          @html.span(class="blend-more", more_icon()),
        ]),
        @html.div(class="blend-wells", [
          well("Primer color", color, value => on_pick(value, color_end)),
          well("Segundo color", color_end, value => on_pick(color, value)),
        ]),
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
  @html.label(class="blend-well", [
    @html.input(input_type=Color, value=color, on_input=on_pick),
    @html.span(name),
  ])
}
