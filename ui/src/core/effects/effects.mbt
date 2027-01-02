///|
extern "js" fn fly_raw(scene : String) -> @js.Promise[Int32] =
  #| async (scene) => { await window.notebookEffects?.fly(scene); return 0; }

///|
extern "js" fn toggle_theme_raw() -> Unit =
  #| () => window.notebookEffects?.toggleTheme()

///|
/// ribbon effect fly to a scene, then run the arrived command
pub fn fly(scene : String, arrived : @cmd.Cmd) -> @cmd.Cmd {
  @cmd.attempt(_ => arrived, () => fly_raw(scene).wait())
}

///|
/// change the theme in localstorage
pub fn toggle_theme() -> @cmd.Cmd {
  @cmd.effect(() => toggle_theme_raw())
}
