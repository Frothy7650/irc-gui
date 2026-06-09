module main

import gui

fn main_view(mut window gui.Window) gui.View {
	w, h := window.window_size()
	mut app := window.state[App]()

	mut message_views := []gui.View{}
	for msg in app.messages {
		message_views << gui.text(
			text:       msg
			text_style: gui.TextStyle{
				family: 'Monospace'
				size:   24
				color:  gui.Color{255, 255, 255, 255}
			}
		)
	}

	return gui.column(
		width:   w
		height:  h
		sizing:  gui.fixed_fixed
		spacing: 6
		content: [
			gui.row(
				sizing:  gui.fit_fit
				spacing: -1.0
				padding: gui.padding_none
				content: [
					gui.column(
						sizing:       gui.fit_fill
						color_border: gui.theme().color_border
						size_border:  2.0
						radius:       0
						padding:      gui.padding_large
						content:      [
							gui.text(
								text:       'nick: ${app.conn.nick}'
								text_style: gui.TextStyle{
									family: 'Monospace'
									size:   24
									color:  gui.Color{255, 255, 255, 255}
								}
							),
						]
					),
					gui.column(
						sizing:       gui.fit_fill
						color_border: gui.theme().color_border
						size_border:  2.0
						radius:       0
						padding:      gui.padding_large
						content:      [
							gui.text(
								text:       if app.conn.channel == '' {
									'not in a channel'
								} else {
									'channel: ${app.conn.channel}'
								}
								text_style: gui.TextStyle{
									family: 'Monospace'
									size:   24
									color:  gui.Color{255, 255, 255, 255}
								}
							),
						]
					),
					gui.column(
						sizing:       gui.fit_fill
						color_border: gui.theme().color_border
						size_border:  2.0
						radius:       0
						padding:      gui.padding_large
						content:      [
							gui.text(
								text:       if app.conn.is_running {
									'connected'
								} else {
									'disconnected'
								}
								text_style: gui.TextStyle{
									family: 'Monospace'
									size:   24
									color:  gui.Color{255, 255, 255, 255}
								}
							),
						]
					),
				]
			),
			gui.rectangle(
				width:  w - 30
				height: 4
				color:  gui.theme().color_border
				sizing: gui.fill_fixed
			),
			gui.column(
				id_scroll: 1
				clip:      true
				sizing:    gui.fill_fill
				padding:   gui.padding_small
				spacing:   4
				content:   message_views
			),
			gui.rectangle(
				width:  w - 30
				height: 4
				color:  gui.theme().color_border
				sizing: gui.fill_fixed
			),
			gui.row(
				h_align: .center
				v_align: .bottom
				sizing:  gui.fill_fit
				padding: gui.padding_small
				spacing: 2
				content: [
					gui.text(
						text:       if app.user_error != '' {
							'error: ${app.user_error}'
						} else {
							''
						}
						text_style: gui.TextStyle{
							family: 'Monospace'
							size:   24
							color:  gui.Color{255, 0, 0, 255}
						}
					),
				]
			),
			gui.row(
				h_align: .center
				sizing:  gui.fill_fit
				padding: gui.padding_none
				spacing: 0
				content: [
					gui.input(
						id_focus:        1
						text:            app.msg_buf
						width:           (w / 20) * 14
						placeholder:     'type here...'
						sizing:          gui.fixed_fit
						on_text_changed: fn (_ &gui.Layout, s string, mut w gui.Window) {
							mut app := w.state[App]()
							app.msg_buf = s
							app.user_error = ''
						}
						on_enter:        fn (_ &gui.Layout, mut _ gui.Event, mut w gui.Window) {
							mut app := w.state[App]()

							if app.msg_buf.starts_with('/quit') {
								app.conn.writeline(app.msg_buf) or { exit(0) }

								exit(0)
							} else if app.msg_buf.starts_with('/disconnect') {
								app.conn.writeline('/quit${app.msg_buf.all_after('/disconnect')}')
								app.clear()

								w.update_view(login_view)
								return
							}

							app.user_error = app.conn.writeline(app.msg_buf) or {
								app.error = err.msg()
								w.update_view(error_view)
								return
							}

							app.msg_buf = ''
						}
					),
					gui.button(
						id_focus:    2
						size_border: 2
						width:       (w / 20) * 1
						height:      55
						content:     [
							gui.text(text: 'Send'),
						]
						on_click:    fn (_ &gui.Layout, mut _ gui.Event, mut w gui.Window) {
							mut app := w.state[App]()

							if app.msg_buf.starts_with('/quit') {
								app.conn.writeline(app.msg_buf) or { exit(0) }

								exit(0)
							} else if app.msg_buf.starts_with('/disconnect') {
								app.conn.writeline('/quit${app.msg_buf.all_after('/disconnect')}')
								app.clear()

								w.update_view(login_view)
								return
							}

							app.conn.writeline(app.msg_buf) or {
								app.error = err.msg()
								w.update_view(error_view)
								return
							}

							app.msg_buf = ''
						}
					),
				]
			),
		]
	)
}
