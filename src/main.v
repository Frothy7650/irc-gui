module main

import frothy7650.vircc
import gui

@[heap]
struct App {
pub mut:
	messages []vircc.IrcMsg
	msg_buf  string
	conn     vircc.IrcConn

	nick string
	ip   string

	error      string
	user_error string

  ip_error   string
  nick_error string
}

pub fn (mut app App) clear() {
	app.messages.clear()
	app.msg_buf = ''
	app.conn = vircc.IrcConn{}
	app.ip = ''
	app.error = ''
}

fn main() {
	mut window := gui.window(
		state:   &App{}
		on_init: fn (mut w gui.Window) {
			w.update_view(login_view)
			w.set_id_focus(1)
		}
	)

	mut t := gui.theme_dark_bordered
	t = t.adjust_font_size(4, 15, 26)!
	window.set_theme(t)
	window.set_color_background(bg_window)
	window.run()
}
