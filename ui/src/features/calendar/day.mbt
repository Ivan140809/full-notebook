///|
using @html {h2, li, p, section, ul}

///|
/// Panel que se abre al pulsar un día o un hito.
fn panel(model : Model, emit : @cmd.Emit[Msg]) -> Html {
  let (title, content) : (String, Html) = match model.panel {
    Closed => return div("")
    Day => day_list(model, emit)
    Form => (form_title(model.form), milestone_form(model, emit))
    Detail(id) =>
      match
        model.milestones.iter().find_first(milestone => milestone.id == id) {
        Some(milestone) =>
          (milestone.title, milestone_detail(model, milestone, emit))
        None => day_list(model, emit)
      }
  }
  section(class="panel", attrs=@html.Attrs::build().aria_label(title), [
    div(class="panel-header", [
      h2(title),
      button(
        class="button button-icon",
        type_="button",
        title="Cerrar",
        on_click=emit(PanelClosed),
        attrs=@html.Attrs::build().aria_label("Cerrar"),
        @components.close_icon(),
      ),
    ]),
    alert(model),
    content,
  ])
}

///|
fn day_list(model : Model, emit : @cmd.Emit[Msg]) -> (String, Html) {
  let milestones = model.milestones_on(model.selected)
  let date = @datetime.day_label(model.selected)
  let title = if milestones.length() == 1 {
    "Hito del \{date}"
  } else {
    "Hitos del \{date}"
  }
  let content = div(class="milestones", [
    if milestones.is_empty() {
      p(class="muted", "No hay hitos este día.")
    } else {
      ul(
        class="milestones",
        milestones.map(milestone => li(milestone_row(milestone, emit))),
      )
    },
    action("Añadir hito", "button button-primary", model, emit(AddStarted)),
  ])
  (title, content)
}

///|
fn milestone_row(
  milestone : @contracts.MilestoneDto,
  emit : @cmd.Emit[Msg],
) -> Html {
  button(
    class="milestone",
    type_="button",
    style=["--tone: \{milestone.color}"],
    on_click=emit(MilestoneOpened(milestone)),
    [
      span(class="milestone-title", milestone.title),
      span(class="muted", time_label(milestone)),
    ],
  )
}

///|
fn milestone_detail(
  model : Model,
  milestone : @contracts.MilestoneDto,
  emit : @cmd.Emit[Msg],
) -> Html {
  let lines : Array[Html] = [
    p(@datetime.full_label(milestone.date)),
    p(class="muted", time_label(milestone)),
  ]
  if milestone.location != "" {
    lines.push(p(class="muted", milestone.location))
  }
  if milestone.description != "" {
    lines.push(p(class="milestone-description", milestone.description))
  }
  div(class="milestones", [
    div(class="detail", style=["--tone: \{milestone.color}"], lines),
    if model.deleting == milestone.id {
      div(class="actions", [
        span("¿Eliminar este hito?"),
        action(
          "Eliminar",
          "button button-danger",
          model,
          emit(DeleteConfirmed(milestone.id)),
        ),
        action("Cancelar", "button", model, emit(DeleteCancelled)),
      ])
    } else {
      div(class="actions", [
        action("Editar", "button", model, emit(EditStarted(milestone))),
        action("Eliminar", "button", model, emit(DeleteRequested(milestone.id))),
      ])
    },
  ])
}

///|
fn time_label(milestone : @contracts.MilestoneDto) -> String {
  if milestone.time == "" {
    "Todo el día"
  } else {
    milestone.time
  }
}

///|
fn action(
  text : String,
  class : String,
  model : Model,
  on_click : @cmd.Cmd,
) -> Html {
  button(class~, type_="button", disabled=model.saving, on_click~, text)
}
