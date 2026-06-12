module main

import gui

fn error_view(mut window gui.Window) gui.View {
	w, h := window.window_size()
	app := window.state[App]()

	return gui.column(
		width:   w
		height:  h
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
						text:       'error!'
						text_style: gui.TextStyle{
							...gui.theme().text_style
							size: 32
						}
					),
				]
			),
			gui.row(
				h_align: .center
				v_align: .middle
				sizing:  gui.fill_fit
				padding: gui.padding_small
				spacing: 4
				content: [
					gui.text(
						text: app.error
						mode: .wrap
					),
				]
			),
			gui.row(
				h_align: .center
				v_align: .bottom
				sizing:  gui.fill_fit
				padding: gui.padding_small
				spacing: 4
				content: [
					gui.button(
						id_focus:    1
						size_border: 2
						width:       (w / 10) * 3
						content:     [
							gui.text(text: 'Back to login'),
						]
						on_click:    fn (_ &gui.Layout, mut _ gui.Event, mut w gui.Window) {
							mut app := w.state[App]()
							app.clear()
							w.update_view(login_view)
						}
					),
          gui.button(
						id_focus:    2
						size_border: 2
						width:       (w / 10) * 3
						content:     [
							gui.text(text: 'Quit'),
						]
						on_click:    fn (_ &gui.Layout, mut _ gui.Event, mut w gui.Window) {
							mut app := w.state[App]()
							app.clear()
							exit(0)
						}
					),
				]
			),
		]
	)
}
