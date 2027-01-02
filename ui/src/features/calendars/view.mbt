///|
using @html {
  type Html,
  button,
  div,
  form,
  h1,
  h2,
  input,
  label,
  p,
  section,
  span,
}

///|
/// `open` se ejecuta al pulsar un calendario.
pub fn calendars(
  open : (@contracts.CalendarDto) -> @cmd.Cmd,
) -> @rabbita.Val[Html] {
  let (model, emit) = @rabbita.create_state_with_init(
    init=emit => {
      let model = Model::new(@datetime.today())
      (
        model,
        @cmd.batch([load_calendars(emit), load_milestones(model.month, emit)]),
      )
    },
    update~,
  )
  model.view(model => view(model, open, emit))
}

///|
fn view(
  model : Model,
  open : (@contracts.CalendarDto) -> @cmd.Cmd,
  emit : @cmd.Emit[Msg],
) -> Html {
  let opened = !(model.form is None)
  div(
    class=if opened { "menu menu-open" } else { "menu" },
    on_keydown=event => {
      if opened && event.key() == "Escape" {
        emit(FormClosed)
      } else {
        @cmd.none
      }
    },
    [
      section(class="menu-main", [
        div(class="menu-header", [h1("Calendarios"), @components.theme_toggle()]),
        if opened {
          div(hidden=true, "")
        } else {
          alert(model)
        },
        if model.loaded && model.calendars.is_empty() {
          p(
            class="muted",
            "Crea tu primer calendario para empezar a añadir hitos.",
          )
        } else {
          div(hidden=true, "")
        },
        div(
          class="cards",
          [
            ..model
            .ordered()
            .map(calendar => card(model, calendar, open(calendar), emit)),
            add_card(emit),
          ],
        ),
      ]),
      match model.form {
        Some(form) => form_panel(model, form, emit)
        None => div(hidden=true, "")
      },
    ],
  )
}

///|
fn alert(model : Model) -> Html {
  if model.error == "" {
    div(hidden=true, "")
  } else {
    p(class="error", attrs=@html.Attrs::build().role("alert"), model.error)
  }
}

///|
fn card(
  model : Model,
  calendar : @contracts.CalendarDto,
  on_open : @cmd.Cmd,
  emit : @cmd.Emit[Msg],
) -> Html {
  let milestones = model.milestones_of(calendar)
  let count = match milestones.length() {
    0 => "Sin hitos este mes"
    1 => "1 hito este mes"
    many => "\{many} hitos este mes"
  }
  let class = if model.has_ended(calendar) { "card card-ended" } else { "card" }
  // El botón del nombre cubre todo el cuadro; los tres puntos quedan encima.
  div(
    class~,
    style=@components.blend_style(calendar.color, calendar.color_end),
    [
      div(class="card-header", [
        button(
          class="card-name",
          type_="button",
          on_click=on_open,
          attrs=@html.Attrs::build().aria_label(
            "Abrir \{calendar.name}. \{count}",
          ),
          calendar.name,
        ),
        button(
          class="card-more",
          type_="button",
          on_click=emit(EditStarted(calendar)),
          attrs=@html.Attrs::build().aria_label("Editar \{calendar.name}"),
          @components.more_icon(),
        ),
      ]),
      mini_month(model, milestones),
      span(class="muted", count),
      if calendar.ends_on == "" {
        span(hidden=true, "")
      } else {
        span(class="card-end", end_label(model, calendar))
      },
    ],
  )
}

///|
/// "Hasta el 4 de febrero"; añade el año si no es el actual.
fn end_label(model : Model, calendar : @contracts.CalendarDto) -> String {
  let day = @datetime.day_label(calendar.ends_on)
  let date = match @datetime.YearMonth::from_iso(calendar.ends_on) {
    Some(month) if month.year != model.month.year => "\{day} de \{month.year}"
    _ => day
  }
  if model.has_ended(calendar) {
    "Terminó el \{date}"
  } else {
    "Hasta el \{date}"
  }
}

///|
/// El mes actual en miniatura: los días con hitos toman el color del primero.
fn mini_month(
  model : Model,
  milestones : Array[@contracts.MilestoneDto],
) -> Html {
  let cells : Array[Html] = []
  for _ in 0..<model.month.leading_blanks() {
    cells.push(span(""))
  }
  for day in 1..<=model.month.days() {
    let date = model.month.date(day)
    let class = if date == model.today {
      "mini-day mini-today"
    } else {
      "mini-day"
    }
    let style = match milestones.iter().find_first(item => item.date == date) {
      Some(milestone) => ["background: \{milestone.color}", "color: #fff"]
      None => []
    }
    cells.push(span(class~, style~, day.to_string()))
  }
  span(class="mini-month", cells)
}

///|
fn add_card(emit : @cmd.Emit[Msg]) -> Html {
  button(class="card card-add", type_="button", on_click=emit(AddStarted), [
    @components.plus_icon(),
    span("Nuevo calendario"),
  ])
}

///|
fn form_panel(
  model : Model,
  values : CalendarForm,
  emit : @cmd.Emit[Msg],
) -> Html {
  let editing = values.editing != ""
  let title = if editing { "Editar calendario" } else { "Nuevo calendario" }
  section(class="panel", attrs=@html.Attrs::build().aria_label(title), [
    div(class="panel-header", [
      h2(title),
      button(
        class="button button-icon",
        type_="button",
        title="Cerrar",
        on_click=emit(FormClosed),
        attrs=@html.Attrs::build().aria_label("Cerrar"),
        @components.close_icon(),
      ),
    ]),
    alert(model),
    form(
      class="form",
      on_submit=emit(Submitted),
      attrs=@html.Attrs::build().novalidate(true),
      [
        label(class="field", [
          span("Nombre"),
          input(
            value=values.name,
            required=true,
            maxlength=80,
            autofocus=true,
            on_input=value => emit(NameChanged(value)),
          ),
        ]),
        @components.blend_picker(values.color, values.color_end, (start, end) => {
          emit(BlendChanged(start, end))
        }),
        label(class="toggle", [
          input(input_type=Checkbox, checked=values.temporary, on_change=_ => {
            emit(TemporaryToggled)
          }),
          span("Calendario temporal"),
        ]),
        if values.temporary {
          label(class="field", [
            span("Último día"),
            input(input_type=Date, value=values.ends_on, on_change=value => {
              emit(EndChanged(value))
            }),
          ])
        } else {
          div(hidden=true, "")
        },
        button(
          class="button button-primary",
          type_="submit",
          disabled=model.saving,
          if model.saving {
            "Guardando"
          } else if editing {
            "Guardar cambios"
          } else {
            "Crear calendario"
          },
        ),
      ],
    ),
    if editing {
      delete_section(model, emit)
    } else {
      div(hidden=true, "")
    },
  ])
}

///|
fn delete_section(model : Model, emit : @cmd.Emit[Msg]) -> Html {
  if model.deleting {
    div(class="delete-confirm", [
      p(
        "Se eliminará con todos sus hitos, de todos los meses. No se puede deshacer.",
      ),
      div(class="actions", [
        button(
          class="button button-danger",
          type_="button",
          disabled=model.saving,
          on_click=emit(DeleteConfirmed),
          "Eliminar",
        ),
        button(
          class="button",
          type_="button",
          disabled=model.saving,
          on_click=emit(DeleteCancelled),
          "Cancelar",
        ),
      ]),
    ])
  } else {
    button(
      class="button button-danger",
      type_="button",
      disabled=model.saving,
      on_click=emit(DeleteRequested),
      "Eliminar calendario",
    )
  }
}
