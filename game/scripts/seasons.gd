class_name Seasons
extends RefCounted
## Every world advances its own 365-day year. Older free games can span many years.

enum { SPRING, SUMMER, AUTUMN, WINTER }
const YEAR := 365
const START := [1, 92, 183, 274]
const NAMES := ["Frühling", "Sommer", "Herbst", "Winter"]
const COLORS := [Color("cbe4bd"), Color("ffe198"), Color("f6c39b"), Color("c2dff4")]


static func index(day: int) -> int:
	var date := posmod(day - 1, YEAR) + 1
	for i in range(WINTER, SPRING, -1):
		if date >= START[i]:
			return i
	return SPRING


static func name_for(day: int) -> String:
	return NAMES[index(day)]


static func dates(day: int, season: int) -> String:
	var base := day - 1 - posmod(day - 1, YEAR)
	var end := int(START[season + 1]) - 1 if season != WINTER else YEAR
	return "%d–%d" % [base + START[season], base + end]
