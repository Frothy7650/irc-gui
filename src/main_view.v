module main

import time
import gui
import frothy7650.vircc

fn tstamp() string {
	return time.now().hhmm()
}

fn echo_msg(nick string, channel string, input string) vircc.IrcMsg {
	if input.starts_with('/me ') {
		action_text := input.all_after('/me ')
		return vircc.IrcMsg{
			prefix:  vircc.Prefix{
				nickname: nick
				type:     vircc.PrefixType.user
			}
			command: vircc.Command('PRIVMSG')
      command_type: .privmsg
			params:  [channel, '\x01ACTION ${action_text}\x01']
		}
	}
	return vircc.IrcMsg{
		prefix:  vircc.Prefix{
			nickname: nick
			type:     vircc.PrefixType.user
		}
		command: vircc.Command('PRIVMSG')
    command_type: .privmsg
		params:  [channel, input]
	}
}

fn render_msg(msg vircc.IrcMsg, _ int, app &App) gui.View {
	trailing := if msg.params.len > 0 { msg.params.last() } else { '' }

	match msg.command {
		string {
			cmd := msg.command as string
			match cmd {
				'PRIVMSG' {
					if trailing.starts_with('\x01ACTION ') && trailing.ends_with('\x01') {
						action_text := trailing[8..trailing.len - 1]
						return gui.row(
							spacing: 8
							padding: gui.Padding{0, 0, 0, 0}
							content: [
								gui.text(
									text:       tstamp()
									text_style: gui.TextStyle{
										size:  20
										color: text_muted
									}
								),
								gui.text(
									text:       '* ${msg.prefix.nickname} ${action_text}'
									text_style: gui.TextStyle{
										family:   'Monospace'
										size:     20
										color:    col_action
										typeface: .italic
									}
								),
							]
						)
					}
					nick_col := nick_color(msg.prefix.nickname)
					is_self := msg.prefix.nickname == app.conn.state.nick
					body_color := if is_self { col_self } else { text_main }
					return gui.row(
						spacing: 8
						padding: gui.Padding{0, 0, 0, 0}
						content: [
							gui.text(
								text:       tstamp()
								text_style: gui.TextStyle{
									size:  20
									color: text_muted
								}
							),
							gui.text(
								text:       '<${msg.prefix.nickname}>'
								text_style: gui.TextStyle{
									size:     20
									color:    nick_col
									typeface: .bold
								}
							),
							gui.text(
								text:       trailing
								text_style: gui.TextStyle{
									family: 'Monospace'
									size:   20
									color:  body_color
								}
							),
						]
					)
				}
				'NOTICE' {
					notice_text := if msg.prefix.nickname.len > 0 {
						'-${msg.prefix.nickname}- ${trailing}'
					} else {
						'** notice ** ${trailing}'
					}
					return gui.row(
						spacing: 8
						padding: gui.Padding{0, 0, 0, 0}
						content: [
							gui.text(
								text:       tstamp()
								text_style: gui.TextStyle{
									size:  20
									color: text_muted
								}
							),
							gui.text(
								text:       notice_text
								text_style: gui.TextStyle{
									family: 'Monospace'
									size:   20
									color:  col_notice
								}
							),
						]
					)
				}
				'JOIN' {
					return gui.row(
						padding: gui.Padding{0, 0, 0, 0}
						content: [
							gui.text(
								text:       tstamp()
								text_style: gui.TextStyle{
									size:  20
									color: text_muted
								}
							),
							gui.text(
								text:       msg.message
								text_style: gui.TextStyle{
									family: 'Monospace'
									size:   20
									color:  col_join
								}
							),
						]
					)
				}
				'PART' {
					return gui.row(
						padding: gui.Padding{0, 0, 0, 0}
						content: [
							gui.text(
								text:       tstamp()
								text_style: gui.TextStyle{
									size:  20
									color: text_muted
								}
							),
							gui.text(
								text:       msg.message
								text_style: gui.TextStyle{
									family: 'Monospace'
									size:   20
									color:  col_part
								}
							),
						]
					)
				}
				'QUIT' {
					return gui.row(
						padding: gui.Padding{0, 0, 0, 0}
						content: [
							gui.text(
								text:       tstamp()
								text_style: gui.TextStyle{
									size:  20
									color: text_muted
								}
							),
							gui.text(
								text:       msg.message
								text_style: gui.TextStyle{
									family: 'Monospace'
									size:   20
									color:  col_quit
								}
							),
						]
					)
				}
				'KICK' {
					return gui.row(
						padding: gui.Padding{0, 0, 0, 0}
						content: [
							gui.text(
								text:       tstamp()
								text_style: gui.TextStyle{
									size:  20
									color: text_muted
								}
							),
							gui.text(
								text:       msg.message
								text_style: gui.TextStyle{
									family: 'Monospace'
									size:   20
									color:  col_kick
								}
							),
						]
					)
				}
				'PING' {
					return gui.row(content: [])
				}
				else {
					if msg.message.len > 0 {
						return gui.row(
							padding: gui.Padding{0, 0, 0, 0}
							content: [
								gui.text(
									text:       tstamp()
									text_style: gui.TextStyle{
										size:  20
										color: text_muted
									}
								),
								gui.text(
									text:       msg.message
									text_style: gui.TextStyle{
										family: 'Monospace'
										size:   20
										color:  text_dim
									}
								),
							]
						)
					}
					return gui.row(content: [])
				}
			}
		}
		int {
			code := msg.command as int
			error_codes := [421, 422, 431, 432, 433, 436, 441, 442, 443, 451, 461, 462, 463, 464,
				465, 467, 471, 473, 475, 481, 482, 501, 502]
			motd_code := 372
			color := if code in error_codes {
				col_error
			} else if code == motd_code {
				text_main
			} else {
				text_dim
			}
			return gui.row(
				padding: gui.Padding{0, 0, 0, 0}
				content: [
					gui.text(
						text:       tstamp()
						text_style: gui.TextStyle{
							size:  20
							color: text_muted
						}
					),
					gui.text(
						text:       msg.message
						text_style: gui.TextStyle{
							family: 'Monospace'
							size:   20
							color:  color
						}
					),
				]
			)
		}
	}
}

fn main_view(mut window gui.Window) gui.View {
	w, h := window.window_size()
	mut app := window.state[App]()

	mut message_views := []gui.View{}
	for i, msg in app.messages {
		message_views << render_msg(msg, i, app)
	}

	status_color := if app.conn.state.is_running { col_notice } else { col_error }
	status_text := if app.conn.state.is_running { 'connected' } else { 'disconnected' }
	channel_text := if app.conn.state.channel == '' {
		'not in a channel'
	} else {
		app.conn.state.channel
	}

	return gui.column(
		width:   w
		height:  h
		sizing:  gui.fixed_fixed
		spacing: 0
		content: [
			gui.row(
				sizing:  gui.fill_fit
				padding: gui.Padding{10, 10, 10, 10}
				color:   bg_panel
				spacing: 24
				content: [
					gui.text(
						text:       app.conn.state.nick
						text_style: gui.TextStyle{
							size:     25
							color:    col_self
							typeface: .bold
						}
					),
					gui.text(
						text:       channel_text
						text_style: gui.TextStyle{
							size:  25
							color: text_dim
						}
					),
					gui.text(
						text:       status_text
						text_style: gui.TextStyle{
							size:  25
							color: status_color
						}
					),
				]
			),
			gui.column(
				id_scroll: 1
				clip:      true
				sizing:    gui.fill_fill
				spacing:   0
				padding:   gui.Padding{4, 4, 4, 4}
				color:     bg_window
				content:   message_views
			),
			gui.row(
				sizing:  gui.fill_fit
				padding: gui.Padding{8, 8, 8, 8}
				color:   bg_panel
				spacing: 8
				content: [
					gui.input(
						id_focus:          1
						text:              app.msg_buf
						placeholder:       'type here...'
						text_style:        gui.TextStyle{
							size:  26
							color: text_main
						}
						placeholder_style: gui.TextStyle{
							size:  26
							color: text_muted
						}
						radius:            gui.radius_small
						color:             bg_input
						color_border:      border_col
						sizing:            gui.fill_fill
						on_text_changed:   fn (_ &gui.Layout, s string, mut w gui.Window) {
							mut app := w.state[App]()
							app.msg_buf = s
							app.user_error = ''
						}
						on_enter:          fn (_ &gui.Layout, mut _ gui.Event, mut w gui.Window) {
							mut app := w.state[App]()

							if app.msg_buf.starts_with('/quit') {
								app.conn.writeline(app.msg_buf) or { exit(0) }
								exit(0)
							} else if app.msg_buf.starts_with('/disconnect') {
								app.conn.writeline('/quit${app.msg_buf.all_after('/disconnect')}')
								app.conn.disconnect()
								app.clear()
								w.update_view(login_view)
								return
							} else if app.msg_buf.starts_with('/clear') {
								app.messages.clear()
								app.msg_buf = ''
								return
							} else if app.msg_buf.starts_with('/join')
								|| app.msg_buf.starts_with('/part') {
								app.messages.clear()
							}

							app.user_error = app.conn.writeline(app.msg_buf) or {
								app.error = err.msg()
								w.update_view(error_view)
								return
							}

							if app.conn.state.channel != '' && (app.msg_buf.starts_with('/me ')
								|| !app.msg_buf.starts_with('/')) {
								app.messages << echo_msg(app.conn.state.nick,
									app.conn.state.channel, app.msg_buf)
							}

							app.msg_buf = ''
						}
					),
					gui.button(
						id_focus:    2
						width:       80
						radius:      gui.radius_small
						height:      10
						color:       col_btn
						color_hover: col_btn_hover
						color_focus: col_btn
						content:     [
							gui.text(
								text:       'Send'
								text_style: gui.TextStyle{
									size:  26
									color: text_main
								}
							),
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

							if app.conn.state.channel != '' && (app.msg_buf.starts_with('/me ')
								|| !app.msg_buf.starts_with('/')) {
								app.messages << echo_msg(app.conn.state.nick,
									app.conn.state.channel, app.msg_buf)
							}

							app.msg_buf = ''
						}
					),
				]
			),
			if app.user_error != '' {
				gui.row(
					padding: gui.Padding{8, 0, 8, 4}
					content: [
						gui.text(
							text:       app.user_error
							text_style: gui.TextStyle{
								size:  20
								color: col_error
							}
						),
					]
				)
			} else {
				gui.row(content: [])
			},
		]
	)
}
