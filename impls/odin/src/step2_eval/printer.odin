package main

import "core:strings"

pr_str :: proc(data: MalType, print_readably := true, allocator := context.temp_allocator) -> string{
    b := strings.builder_make(allocator)
    write_form(&b, data, print_readably)
    return strings.to_string(b)
}

write_form :: proc(b: ^strings.Builder, data: MalType, print_readably: bool) {
    switch d in data {
    case MalSymbol:
        strings.write_string(b, string(d))

    case MalInt:
        strings.write_i64(b, i64(d))

    case MalString:
        if print_readably {
            strings.write_byte(b, '"')
            for ch in string(d) {
                switch ch {
                case '\\':
                    strings.write_string(b, "\\\\")
                case '\"':
                    strings.write_string(b, "\\\"")
                case '\n':
                    strings.write_string(b, "\\n")
                case:
                    strings.write_rune(b, ch)
                }
                
            }
            strings.write_byte(b, '"')
        } else {
            strings.write_string(b, string(d))
        }
    case MalBool:
        if bool(d) == true do strings.write_string(b, "true")
        else do strings.write_string(b, "false")
    case MalNil:
        strings.write_string(b, "nil")
    case MalList:
        strings.write_byte(b, '(')
        for item, i in d {
            if i > 0 do strings.write_byte(b, ' ')
            write_form(b, item, print_readably)
        }
        strings.write_byte(b, ')')
    case MalVector:
        strings.write_byte(b, '[')
        for item, i in d {
            if i > 0 do strings.write_byte(b, ' ')
            write_form(b, item, print_readably)
        }
        strings.write_byte(b, ']')
    case MalFunc:
    }
}
