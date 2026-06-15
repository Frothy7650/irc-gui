module main

import gui

fn error_view(mut window gui.Window) gui.View {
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
								text:       'error!'
								text_style: gui.TextStyle{
									size:  32
									color: col_error
								}
							),
						]
					),
					gui.text(
						text:       app.error
						mode:       .wrap
						text_style: gui.TextStyle{
							size:  20
							color: text_main
						}
					),
					gui.row(
						h_align: .center
						spacing: 8
						content: [
							gui.button(
								id_focus:    1
								radius:      gui.radius_small
								width:       (w / 10) * 3
								color:       col_btn
								color_hover: col_btn_hover
								color_focus: col_btn
								content:     [
									gui.text(
										text:       'Back to login'
										text_style: gui.TextStyle{
											size:  20
											color: text_main
										}
									),
								]
								on_click:    fn (_ &gui.Layout, mut _ gui.Event, mut w gui.Window) {
									mut app := w.state[App]()
									app.clear()
									w.update_view(login_view)
								}
							),
							gui.button(
								id_focus:    2
								radius:      gui.radius_small
								width:       (w / 10) * 3
								color:       col_btn
								color_hover: col_btn_hover
								color_focus: col_btn
								content:     [
									gui.text(
										text:       'Quit'
										text_style: gui.TextStyle{
											size:  20
											color: text_main
										}
									),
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
			),
		]
	)
}
