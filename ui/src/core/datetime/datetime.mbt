///|
/// Month and year of a date.
#derive(Eq)
pub(all) struct YearMonth {
  year : Int32
  month : Int32
}

///|
/// Returns the current date in the format AAAA-MM-DD
pub extern "js" fn today() -> String =
  #| () => {
  #|   const d = new Date();
  #|   const pad = (n) => String(n).padStart(2, "0");
  #|   return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
  #| }

///|
/// month and year of the current date.
pub fn YearMonth::from_iso(date : String) -> YearMonth? {
  guard date.split("-").to_array() is [year, month, _] else { return None }
  let year = @string.parse_int(year) catch { _ => return None }
  let month = @string.parse_int(month) catch { _ => return None }
  guard month is (1..<=12) else { return None }
  Some({ year, month, })
}

///|
pub fn YearMonth::next(self : YearMonth) -> YearMonth {
  if self.month == 12 {
    { year: self.year + 1, month: 1, }
  } else {
    { ..self, month: self.month + 1, }
  }
}

///|
pub fn YearMonth::previous(self : YearMonth) -> YearMonth {
  if self.month == 1 {
    { year: self.year - 1, month: 12, }
  } else {
    { ..self, month: self.month - 1, }
  }
}

///|
pub fn YearMonth::days(self : YearMonth) -> Int32 {
  let { year, month, } = self
  match month {
    2 =>
      if (year % 4 == 0 && year % 100 != 0) || year % 400 == 0 {
        29
      } else {
        28
      }
    4 | 6 | 9 | 11 => 30
    _ => 31
  }
}

///|
/// ¿blank days at the beginning of the month
pub fn YearMonth::leading_blanks(self : YearMonth) -> Int32 {
  let (year, month) = if self.month < 3 {
    (self.year - 1, self.month + 12)
  } else {
    (self.year, self.month)
  }
  let weekday = (
      1 + 13 * (month + 1) / 5 + year + year / 4 - year / 100 + year / 400
    ) %
    7
  (weekday + 5) % 7
}

///|
///constructs the date string in the format AAAA-MM-DD
pub fn YearMonth::date(self : YearMonth, day : Int32) -> String {
  let pad = (n : Int32) => n.to_string().pad_start(2, '0')
  "\{self.year}-\{pad(self.month)}-\{pad(day)}"
}

///|
/// text as month year
pub fn YearMonth::label(self : YearMonth) -> String {
  "\{month_names[self.month - 1]} \{self.year}"
}

///|
let month_names : Array[String] = [
  "Enero", "Febrero", "Marzo", "Abril", "Mayo", "Junio", "Julio", "Agosto", "Septiembre",
  "Octubre", "Noviembre", "Diciembre",
]

///|
let weekday_names : Array[String] = [
  "Lunes", "Martes", "Miércoles", "Jueves", "Viernes", "Sábado", "Domingo",
]

///|
/// Mes y día de una fecha AAAA-MM-DD.
fn split_date(date : String) -> (YearMonth, Int32)? {
  guard YearMonth::from_iso(date) is Some(month) else { return None }
  guard date.split("-").to_array() is [_, _, day] else { return None }
  let day = @string.parse_int(day) catch { _ => return None }
  Some((month, day))
}

///|
/// Fecha en palabras: "4 de enero". Vacía si la fecha no es válida.
pub fn day_label(date : String) -> String {
  guard split_date(date) is Some((month, day)) else { return "" }
  "\{day} de \{month_names[month.month - 1].to_lower()}"
}

///|
/// Fecha completa: "Lunes 4 de enero de 2027".
pub fn full_label(date : String) -> String {
  guard split_date(date) is Some((month, day)) else { return "" }
  let weekday = weekday_names[(month.leading_blanks() + day - 1) % 7]
  "\{weekday} \{day_label(date)} de \{month.year}"
}
