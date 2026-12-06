class_name StatModifier extends Resource

enum Operation {
	ADD,
	SUBTRACT,
	MULTIPLY,
	DIVIDE,
	SET
}

@export var stat: StringName
@export var amount: float
@export var operation: Operation
