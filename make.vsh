#!/usr/bin/env -S v run

import build

const app_name = 'bin/irc-gui'

mut context := build.context(
	default: 'build'
)

context.task(
	name: 'build'
	run:  |self| system('v src/. -o ${app_name}')
)

context.task(
	name: 'build-debug'
	run:  |self| system('v -g src/. -o ${app_name}')
)

context.task(
	name:    'build-prod'
	depends: ['format']
	run:     |self| system('v -prod src/. -o ${app_name}')
)

context.task(
  name: 'windows'
  run:  |self| system('v -cc msvc src/. -o ${app_name}')
)

context.task(
	name: 'quick'
	run:  |self| system('v -cc tcc -d none -cflags "-O0" src/. -o ${app_name}')
)

context.task(
	name: 'format'
	run:  |self| system('v fmt -w src/*.v')
)

context.run()
