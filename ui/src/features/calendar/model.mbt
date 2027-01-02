///|
#derive(Eq)
pub(all) struct MilestoneForm {
  /// Id del hito que se edita; vacío si es uno nuevo.
  editing : String
  title : String
  description : String
  location : String
  color : String
  date : String
  time : String
}

///|
#derive(Eq)
pub(all) struct Model {
  today : String
  month : @datetime.YearMonth
  selected : String
  milestones : Array[@contracts.MilestoneDto]
  form : MilestoneForm
  /// Si los tres puntos del selector de color están desplegados.
  more_colors : Bool
  /// Id del hito que espera confirmación para eliminarse.
  deleting : String
  saving : Bool
  error : String
}

///|
/// Colores rápidos del formulario.
let palette : Array[(String, String)] = [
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
fn MilestoneForm::blank(date : String, color : String) -> MilestoneForm {
  {
    editing: "",
    title: "",
    description: "",
    location: "",
    color,
    date,
    time: "",
  }
}

///|
fn MilestoneForm::edit(milestone : @contracts.MilestoneDto) -> MilestoneForm {
  {
    editing: milestone.id,
    title: milestone.title,
    description: milestone.description,
    location: milestone.location,
    color: milestone.color,
    date: milestone.date,
    time: milestone.time,
  }
}

///|
pub fn Model::new(today : String) -> Model {
  {
    today,
    month: @datetime.YearMonth::from_iso(today).unwrap_or({
      year: 2027,
      month: 1,
    }),
    selected: today,
    milestones: [],
    form: MilestoneForm::blank(today, palette[0].1),
    more_colors: false,
    deleting: "",
    saving: false,
    error: "",
  }
}

///|
pub fn Model::milestones_on(
  self : Model,
  date : String,
) -> Array[@contracts.MilestoneDto] {
  self.milestones.filter(milestone => milestone.date == date)
}

///|
/// Un color es personalizado si no está entre los rápidos.
pub fn MilestoneForm::has_custom_color(self : MilestoneForm) -> Bool {
  !palette.iter().any(entry => entry.1 == self.color)
}
