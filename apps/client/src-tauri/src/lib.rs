mod commands;
mod state;
use tauri::Manager;
// This file contains the main entry point for the Tauri application, which sets up the application state and registers the command handlers for the calendar and milestone features.
#[cfg_attr(mobile, tauri::mobile_entry_point)]
pub fn run() {
    tauri::Builder::default()
        .setup(|app| {
            let data_dir = app.path().app_data_dir()?;
            app.manage(state::AppState::new(&data_dir)?);
            Ok(())
        })
        .invoke_handler(tauri::generate_handler![
            commands::calendar::create_calendar,
            commands::calendar::update_calendar,
            commands::calendar::delete_calendar,
            commands::calendar::list_calendars,
            commands::calendar::create_milestone,
            commands::calendar::update_milestone,
            commands::calendar::delete_milestone,
            commands::calendar::list_milestones,
        ])
        .run(tauri::generate_context!())
        .expect("No se pudo iniciar Full-Notebook");
}
