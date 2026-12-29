package main

import "core:fmt"
import "core:os"
import r "core:text/regex"
import "core:strconv"

PATTERN :: "[\\s,]*(~@|[\\[\\]{}()'`~^@]|\"(?:\\\\.|[^\\\\\"])*\"?|;.*|[^\\s\\[\\]{}('\"`,;)]*)"


Reader :: struct {
    tokens: [dynamic]string,
    pos: u32
}

read_str :: proc(line: string) -> MalType {
    reader := Reader{tokenize(line), 0}
    return read_form(&reader)
}

read_form :: proc(r: ^Reader) -> MalType {
    if r.tokens[r.pos] == "(" {
        r.pos += 1
        return read_list(r)
    } else {
        return read_atom(r)
    }
    
    return nil
}

read_list :: proc(r: ^Reader) -> MalType {
    list := make(MalList)
    for int(r.pos) < len(r.tokens) && r.tokens[r.pos] != ")" {
        append(&list, read_form(r))
    }
    if int(r.pos) >= len(r.tokens) {
        fmt.println("ERROR: expected ')', got end of input")
        return nil
    }
    r.pos += 1
    return list
}

read_atom :: proc(r: ^Reader) -> MalType {
    token := r.tokens[r.pos]
    r.pos += 1
    if n, is_int := strconv.parse_i64(token); is_int {
        return MalInt(n)
    }
    return MalSymbol(token)
}


tokenize :: proc(line: string) -> [dynamic]string {
    it, err := r.create_iterator(line, PATTERN)
    if err != nil {
        fmt.println("ERROR: tokenizing failed:\n", err)
        os.exit(1)
    }

    tokens := make([dynamic]string)
    for groups in r.match(&it) {
        append(&tokens, groups.groups[1])
        
    }
    return tokens
}
