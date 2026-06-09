module main

import frothy7650.vircc
import gui

fn login_view(mut window gui.Window) gui.View {
	w, h := window.window_size()
	app := window.state[App]()

	return gui.column(
		width:   w
		height:  h
		h_align: .center
		v_align: .middle
		sizing:  gui.fixed_fixed
		spacing: 0
		content: [
			gui.row(
				h_align: .center
				v_align: .top
				sizing:  gui.fill_fit
				padding: gui.padding_small
				spacing: 4
				content: [
					gui.text(
						text:       'Login'
						text_style: gui.TextStyle{
							family: 'Monospace'
							size:   32
							color:  gui.Color{255, 255, 255, 255}
						}
					),
				]
			),
			gui.row(
				h_align: .center
				sizing:  gui.fill_fit
				padding: gui.padding_small
				spacing: 4
				content: [
					gui.input(
						id_focus:        1
						text:            app.nick
						width:           500
						placeholder:     'nickname...'
						sizing:          gui.fixed_fit
						on_text_changed: fn (_ &gui.Layout, s string, mut w gui.Window) {
							mut app := w.state[App]()
							app.nick = s
						}
						on_enter:        fn (_ &gui.Layout, mut _ gui.Event, mut w gui.Window) {
							mut app := w.state[App]()
							app.nick = app.nick.trim_space()
							w.set_id_focus(2)
						}
					),
				]
			),
			gui.row(
				h_align: .center
				sizing:  gui.fill_fit
				padding: gui.padding_small
				spacing: 4
				content: [
					gui.input(
						id_focus:        2
						text:            app.ip
						width:           500
						height:          1
						placeholder:     'irc.example.chat...'
						sizing:          gui.fixed_fit
						on_text_changed: fn (_ &gui.Layout, s string, mut w gui.Window) {
							mut app := w.state[App]()
							app.ip = s
						}
						on_enter:        fn (_ &gui.Layout, mut _ gui.Event, mut w gui.Window) {
							mut app := w.state[App]()
							app.ip = app.ip.trim_space()
							w.set_id_focus(3)
						}
					),
				]
			),
			gui.row(
				h_align: .center
				v_align: .bottom
				padding: gui.padding_small
				sizing:  gui.fixed_fit
				spacing: 4
				content: [
					gui.button(
						id_focus:    3
						size_border: 2
						width:       390
						height:      55
						content:     [
							gui.text(text: 'Connect'),
						]
						on_click:    fn (_ &gui.Layout, mut _ gui.Event, mut w gui.Window) {
							mut app := w.state[App]()
							app.conn = vircc.connect(app.ip, '6667', app.nick) or {
								app.error = err.msg()
								w.update_view(error_view)
								return
							}

							app.conn.color = false
							w.update_view(main_view)
							w.set_id_focus(1)

							app.conn.login() or {
								app.error = err.msg()
								w.update_view(error_view)
								return
							}

							go fn [mut app, mut w] () {
								for app.conn.is_running {
									line := app.conn.readline() or { exit(err.code()) }
									app.messages << line
									w.update_window()
									if !w.has_focus() {
										w.set_id_focus(1)
										w.native_notification(
											title: 'new message from ${app.ip}'
											body:  line
										)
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
