package main

import "core:bufio"
import "core:fmt"
import "core:os"
import "core:io"

read :: proc(r: ^bufio.Reader) -> (MalType, io.Error) {
    line, more := read_line("user> ")
    if !more do return MalSymbol(""), io.Error.EOF
    return read_str(line), nil
}

eval :: proc(ast: MalType, env: map[MalSymbol]MalFunc) -> (result: MalType, ok: bool)  {
    #partial switch d in ast {
    case MalSymbol:
        value, found := env[d]
        if !found {
            fmt.eprintfln("ERROR: '%s' not found", d)
            return nil, false
        }
        return value, true
        
    case MalList:
        if len(d) == 0 do return ast, true
        evaled := make([dynamic]MalType, context.temp_allocator)
        for item in d {
            value := eval(item, env) or_return
            append(&evaled, value)
        }

        f, is_func := evaled[0].(MalFunc)
        if !is_func {
            fmt.eprintln("ERROR: the first item in the list is not a function")
            return nil, false
        }

        return f(..evaled[1:]), true

    case MalVector:
        if len(d) == 0 do return ast, true
        for i := 0; i < len(d); i += 1 {
            value, ok := eval(d[i],env)
            if !ok {
                fmt.eprintln("ERROR: a vector item is faulty")
                return nil, false
            }
            d[i] = value
        }
    }
    
    return ast, true
}

print :: proc(data: MalType) {
    line := pr_str(data)
    fmt.println(line)
}


main :: proc() {
    r: bufio.Reader
	bufio.reader_init(&r, os.to_stream(os.stdin))
	defer bufio.reader_destroy(&r)

    repl_env := make(map[MalSymbol]MalFunc)
    repl_env["+"] = proc(args: ..MalType) -> MalType { return args[0].(MalInt) + args[1].(MalInt) }
    repl_env["-"] = proc(args: ..MalType) -> MalType { return args[0].(MalInt) - args[1].(MalInt) }
    repl_env["*"] = proc(args: ..MalType) -> MalType { return args[0].(MalInt) * args[1].(MalInt) }
    repl_env["/"] = proc(args: ..MalType) -> MalType { return args[0].(MalInt) / args[1].(MalInt) }
    
    running := true
    
    repl: for running {
        line, err := read(&r)
        #partial switch err {
        case .EOF:
            break repl
        case nil:
            break
        case:
            fmt.eprintln("ERROR: Reading line failed:\n", err)
        }
        
        evaled, ok := eval(line, repl_env)
        if ok {
            print(evaled)
        }
    }
}
