///|
using @html {form, h1, input, label, textarea}

///|
pub fn calendar(
  calendar : @contracts.CalendarDto,
  back : @cmd.Cmd,
) -> @rabbita.Val[Html] {
  let (model, emit) = @rabbita.create_state_with_init(
    init=emit => {
      let model = Model::new(calendar, @datetime.today())
      (model, load_milestones(calendar.id, model.month, emit))
    },
    update~,
  )
  model.view(model => view(model, back, emit))
}

///|
fn view(model : Model, back : @cmd.Cmd, emit : @cmd.Emit[Msg]) -> Html {
  let opened = model.panel != Closed
  div(
    class=if opened { "calendar calendar-open" } else { "calendar" },
    on_keydown=event => {
      if opened && event.key() == "Escape" {
        emit(PanelClosed)
      } else {
        @cmd.none
      }
    },
    [
      section(class="calendar-main", [
        div(class="calendar-header", [
          div(
            class="calendar-name",
            style=@components.blend_style(
              model.calendar.color,
              model.calendar.color_end,
            ),
            [
              button(
                class="button button-icon",
                type_="button",
                on_click=back,
                attrs=@html.Attrs::build().aria_label("Volver a calendarios"),
                @components.back_icon(),
              ),
              span(model.calendar.name),
              @components.theme_toggle(),
            ],
          ),
          h1(model.month.label()),
          button(class="button", on_click=emit(PreviousMonth), "Anterior"),
          button(class="button", on_click=emit(NextMonth), "Siguiente"),
        ]),
        if opened {
          div(hidden=true, "")
        } else {
          alert(model)
        },
        month_grid(model, emit),
      ]),
      panel(model, emit),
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
fn form_title(form : MilestoneForm) -> String {
  let title = if form.editing == "" { "Nuevo hito" } else { "Editar hito" }
  match @datetime.day_label(form.date) {
    "" => title
    date => "\{title} del \{date}"
  }
}

///|
fn milestone_form(model : Model, emit : @cmd.Emit[Msg]) -> Html {
  let values = model.form
  let editing = values.editing != ""
  form(
    class="form",
    on_submit=emit(Submitted),
    attrs=@html.Attrs::build().novalidate(true),
    [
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
      @components.color_picker(values.color, color => emit(ColorChanged(color))),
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
      action("Cancelar", "button", model, emit(FormCancelled)),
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
