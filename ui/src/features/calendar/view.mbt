///|
using @html {form, h1, input, label, textarea}

///|
/// Componente de la pantalla: une el ViewModel con la vista.
pub fn calendar() -> @rabbita.Val[Html] {
  let (model, emit) = @rabbita.create_state_with_init(
    init=emit => {
      let model = Model::new(@datetime.today())
      (model, load_milestones(model.month, emit))
    },
    update~,
  )
  model.view(model => view(model, emit))
}

///|
fn view(model : Model, emit : @cmd.Emit[Msg]) -> Html {
  div(class="calendar", [
    section(class="calendar-main", [
      div(class="calendar-header", [
        h1(model.month.label()),
        button(class="button", on_click=emit(PreviousMonth), "Anterior"),
        button(class="button", on_click=emit(NextMonth), "Siguiente"),
      ]),
      month_grid(model, emit),
    ]),
    section(class="calendar-side", [
      div(
        attrs=@html.Attrs::build().role("alert"),
        if model.error == "" {
          []
        } else {
          [p(class="error", model.error)]
        },
      ),
      day_detail(model, emit),
      milestone_form(model, emit),
    ]),
  ])
}

///|
fn milestone_form(model : Model, emit : @cmd.Emit[Msg]) -> Html {
  let values = model.form
  let editing = values.editing != ""
  // WebKit deja como inválida una hora borrada por código y bloquearía el envío;
  // por eso validan `update` y Rust.
  form(
    class="form",
    on_submit=emit(Submitted),
    attrs=@html.Attrs::build().novalidate(true),
    [
      h2(if editing { "Editar hito" } else { "Nuevo hito" }),
      field(
        "Título",
        input(value=values.title, required=true, maxlength=160, on_input=value => {
          emit(TitleChanged(value))
        }),
      ),
      div(class="time-row", [
        field(
          "Fecha",
          input(input_type=Date, value=values.date, required=true, on_change=value => {
            emit(DateChanged(value))
          }),
        ),
        field(
          "Hora (opcional)",
          input(input_type=Time, value=values.time, on_change=value => {
            emit(TimeChanged(value))
          }),
        ),
      ]),
      color_picker(model, emit),
      field(
        "Lugar (opcional)",
        input(value=values.location, maxlength=200, on_input=value => {
          emit(LocationChanged(value))
        }),
      ),
      field(
        "Descripción (opcional)",
        textarea(
          value=values.description,
          rows=3,
          maxlength=10000,
          on_input=value => emit(DescriptionChanged(value)),
          "",
        ),
      ),
      submit(
        if editing {
          "Guardar cambios"
        } else {
          "Guardar hito"
        },
        model.saving,
      ),
      if editing {
        action("Cancelar edición", "button", model, emit(EditCancelled))
      } else {
        div("")
      },
    ],
  )
}

///|
fn color_picker(model : Model, emit : @cmd.Emit[Msg]) -> Html {
  let current = model.form.color
  let custom = model.form.has_custom_color()
  // Un color personalizado en uso siempre queda a la vista.
  let expanded = model.more_colors || custom
  div(
    class="swatches",
    attrs=@html.Attrs::build().role("group").aria_label("Color"),
    [
      ..palette.map(entry => {
        let (name, color) = entry
        let selected = color == current
        button(
          class=if selected { "swatch swatch-selected" } else { "swatch" },
          type_="button",
          title=name,
          style=["background: \{color}"],
          on_click=emit(ColorChanged(color)),
          attrs=@html.Attrs::build()
            .aria_label(name)
            .aria_pressed(selected.to_string()),
          "",
        )
      }),
      button(
        class="swatch swatch-icon",
        type_="button",
        title="Más colores",
        on_click=emit(MoreColorsToggled),
        attrs=@html.Attrs::build()
          .aria_label("Más colores")
          .aria_expanded(expanded.to_string()),
        @components.more_icon(),
      ),
      if expanded {
        brush(current, custom, emit)
      } else {
        span("")
      },
    ],
  )
}

///|
/// Abre el selector del sistema. Solo se pinta con colores personalizados,
/// para no repetir el color rápido que ya está marcado.
fn brush(current : String, custom : Bool, emit : @cmd.Emit[Msg]) -> Html {
  label(
    class=if custom {
      "swatch swatch-icon swatch-selected"
    } else {
      "swatch swatch-icon"
    },
    title="Elegir cualquier color",
    [
      @components.brush_icon(if custom { current } else { "none" }),
      input(
        input_type=Color,
        value=current,
        on_input=value => emit(ColorChanged(value)),
        attrs=@html.Attrs::build().aria_label("Elegir cualquier color"),
      ),
    ],
  )
}

///|
fn field(name : String, control : Html) -> Html {
  label(class="field", [span(name), control])
}

///|
fn submit(text : String, saving : Bool) -> Html {
  button(
    class="button button-primary",
    type_="submit",
    disabled=saving,
    if saving {
      "Guardando"
    } else {
      text
    },
  )
}
