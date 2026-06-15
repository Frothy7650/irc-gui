module main

import frothy7650.vircc
import gui

fn login_view(mut window gui.Window) gui.View {
	w, h := window.window_size()
	app := window.state[App]()

	input_style := gui.TextStyle{
		size:  26
		color: text_main
	}
	placeholder_style := gui.TextStyle{
		size:  26
		color: text_muted
	}

	return gui.column(
		width:   w
		height:  h
		h_align: .center
		v_align: .middle
		sizing:  gui.fixed_fixed
		spacing: 0
		content: [
			gui.column(
				width:   440
				sizing:  gui.fixed_fit
				color:   bg_panel
				radius:  gui.radius_medium
				padding: gui.padding_large
				spacing: 12
				content: [
					gui.row(
						h_align: .center
						content: [
							gui.text(
								text:       'Login'
								text_style: gui.TextStyle{
									size:  32
									color: text_main
								}
							),
						]
					),
					gui.input(
						id_focus:          1
						text:              app.nick
						placeholder:       'nickname...'
						text_style:        input_style
						placeholder_style: placeholder_style
						radius:            gui.radius_small
						color:             bg_input
						color_border:      border_col
						sizing:            gui.fill_fit
						on_text_changed:   fn (_ &gui.Layout, s string, mut w gui.Window) {
							mut app := w.state[App]()
							app.nick = s
							app.nick_error = ''
						}
						on_enter:          fn (_ &gui.Layout, mut _ gui.Event, mut w gui.Window) {
							mut app := w.state[App]()
							app.nick = app.nick.trim_space()
							if app.nick.len == 0 {
								app.nick_error = 'no nick provided'
								return
							}
							w.set_id_focus(2)
						}
					),
					if app.nick_error != '' {
						gui.text(
							text:       app.nick_error
							text_style: gui.TextStyle{
								size:  20
								color: col_error
							}
						)
					} else {
						gui.row(content: [])
					},
					gui.input(
						id_focus:          2
						text:              app.ip
						placeholder:       'irc.example.chat...'
						text_style:        input_style
						placeholder_style: placeholder_style
						radius:            gui.radius_small
						color:             bg_input
						color_border:      border_col
						sizing:            gui.fill_fit
						on_text_changed:   fn (_ &gui.Layout, s string, mut w gui.Window) {
							mut app := w.state[App]()
							app.ip_error = ''
							app.ip = s
						}
						on_enter:          fn (_ &gui.Layout, mut _ gui.Event, mut w gui.Window) {
							mut app := w.state[App]()
							app.ip = app.ip.trim_space()
							if app.ip.len == 0 {
								app.ip_error = 'no ip provided'
								return
							}
							w.set_id_focus(3)
						}
					),
					if app.ip_error != '' {
						gui.text(
							text:       app.ip_error
							text_style: gui.TextStyle{
								size:  20
								color: col_error
							}
						)
					} else {
						gui.row(content: [])
					},
					gui.button(
						id_focus:    3
						radius:      gui.radius_small
						height:      2
						width:       320
						color:       col_btn
						color_hover: col_btn_hover
						color_focus: col_btn
						content:     [
							gui.text(
								text:       'Connect'
								text_style: gui.TextStyle{
									size:  20
									color: text_main
								}
							),
						]
						on_click:    fn (_ &gui.Layout, mut _ gui.Event, mut w gui.Window) {
							mut app := w.state[App]()
							if app.nick_error != '' {
								w.set_id_focus(1)
								return
							}
							if app.ip_error != '' {
								w.set_id_focus(3)
								return
							}
							app.conn = vircc.connect(app.ip, '6667', app.nick) or {
								app.error = err.msg()
								w.update_view(error_view)
								return
							}

							app.conn.cfg.use_internal_formatting = true
							w.update_view(main_view)
							w.set_id_focus(1)

							app.conn.login() or {
								app.error = err.msg()
								w.update_view(error_view)
								return
							}

							go fn [mut app, mut w] () {
								for app.conn.state.is_running {
									msg := app.conn.readline() or {
										app.error = err.msg()
										w.update_view(error_view)
										w.set_id_focus(1)
										return
									}

									app.messages << msg
									w.update_window()

									if !w.has_focus() {
										w.set_id_focus(1)
										if (msg.command_type == .privmsg
											|| msg.command_type == .notice)
											&& msg.message.trim_space() != '' {
											w.native_notification(
												title: 'new message from ${app.ip}'
												body:  msg.message
											)
										}
									}
								}
							}()
						}
					),
				]
			),
		]
	)
}
