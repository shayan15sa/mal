package main

import "core:bufio"
import "core:fmt"
import "core:os"
import "core:strings"
import "core:io"

read :: proc(r: ^bufio.Reader) -> (string, io.Error) {
    line, err := bufio.reader_read_string(r, '\n')
    if err != nil {
        return "", err
    }
    return line, nil
}

eval :: proc(line: string) -> string {
    return line
}

print :: proc(line: string) {
    fmt.println(line)
}


main :: proc() {
    r: bufio.Reader
	bufio.reader_init(&r, os.to_stream(os.stdin))
	defer bufio.reader_destroy(&r)
    
    running := true
    
    for running {
        fmt.print("user> ")
        line, err := read(&r)
        if err != nil {
            fmt.eprintln("ERROR: Reading line failed:\n", err)
        }
        evaled := eval(line)
        print(evaled)
    }
}
