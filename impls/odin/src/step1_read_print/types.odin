package main

MalSymbol :: distinct string
MalInt    :: distinct i64
MalString :: distinct string
MalBool   :: distinct bool
MalNil    :: distinct struct {}
MalVector :: distinct [dynamic]MalType
MalList   :: distinct [dynamic]MalType

MalType :: union {
	MalSymbol,
	MalInt,
    MalString,
    MalBool,
    MalNil,
    MalVector,
	MalList,
}
