package main

import "core:fmt"
import "core:os"
import r "core:text/regex"
import "core:strconv"
import "core:strings"

PATTERN :: "[\\s,]*(~@|[\\[\\]{}()'`~^@]|\"(?:\\\\.|[^\\\\\"])*\"?|;.*|[^\\s\\[\\]{}('\"`,;)]*)"


Reader :: struct {
    tokens: [dynamic]string,
    pos: u32
}

read_str :: proc(line: string) -> MalType {
    reader := Reader{tokenize(line), 0}
    if len(reader.tokens) == 0 {
        return MalType(nil)
    }
    return read_form(&reader)
}

read_form :: proc(r: ^Reader) -> MalType {
    switch r.tokens[r.pos] {
    case "(":
        r.pos += 1
        return read_list(r)
    case "[":
        r.pos += 1
        return read_vector(r)
    case:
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

read_vector :: proc(r: ^Reader) -> MalType {
    vector := make(MalVector)
    for int(r.pos) < len(r.tokens) && r.tokens[r.pos] != "]" {
        append(&vector, read_form(r))
    }
    if int(r.pos) >= len(r.tokens) {
        fmt.println("ERROR: expected ']', got end of input")
        return nil
    }
    r.pos += 1
    return vector
}


read_atom :: proc(r: ^Reader) -> MalType {
    token := r.tokens[r.pos]
    r.pos += 1
    if n, is_int := strconv.parse_i64(token); is_int {
        return MalInt(n)
    } else if token == "false" {
        return MalBool(false) 
    } else if token == "true" {
        return MalBool(true)
    } else if token == "nil" {
        return MalNil({})
    } else if string(token)[0] == '\"' {
        return read_string(token)
    }
    return MalSymbol(token)
}

read_string :: proc(s_token: string) -> MalString {
    b := strings.builder_make(context.allocator)

    if s_token[0] == '\"' {
        for i := 1; i < len(s_token); i += 1 {
            if s_token[i] == '\"' do return MalString(strings.to_string(b))
            if s_token[i] == '\\' {
                switch s_token[i+1] {
                case '\\':
                    strings.write_byte(&b, '\\')
                    i += 1
                case '\"':
                    strings.write_byte(&b, '\"')
                    i += 1
                case 'n':
                    strings.write_byte(&b, '\n')
                    i += 1
                }
            } else {
                strings.write_byte(&b, s_token[i])
            }
        }
    }

    fmt.println("ERROR: expected '\"', got end of input")
    return MalString("")
}


tokenize :: proc(line: string) -> [dynamic]string {
    it, err := r.create_iterator(line, PATTERN)
    if err != nil {
        fmt.println("ERROR: tokenizing failed:\n", err)
        os.exit(1)
    }

    tokens := make([dynamic]string)
    for groups in r.match(&it) {
        token := groups.groups[1]
        if len(token) == 0 || token[0] == ';' do continue
        append(&tokens, token)
        
    }
    return tokens
}
