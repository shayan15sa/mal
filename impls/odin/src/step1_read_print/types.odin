package main

MalSymbol :: distinct string
MalInt    :: distinct i64
MalList   :: distinct [dynamic]MalType

MalType :: union {
	MalSymbol,
	MalInt,
	MalList,
}
