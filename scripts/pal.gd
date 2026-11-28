class_name Pal
## Renk paleti

static var TILE: Array[Color] = [
	Color("#FF8A3D"), # turuncu
	Color("#F2545B"), # çilek
	Color("#9B6DFF"), # lavanta
	Color("#3FA2F7"), # gök
	Color("#3CCB8E"), # nane
	Color("#F78FB3"), # pembe
	Color("#F5B70A"), # bal
	Color("#2CC5C8"), # turkuaz
]

static var BG_TOP := Color("#FFF3D1")
static var BG_BOTTOM := Color("#FFC861")
static var WAX := Color("#E9A93A")
static var WAX_DARK := Color("#B9761A")
static var CREAM := Color("#FFF8E7")
static var CREAM_DARK := Color("#F3DDB0")
static var BROWN := Color("#6B3E12")
static var BROWN_SOFT := Color("#9A6A35")
static var GREEN := Color("#4CC764")
static var ORANGE := Color("#FF9F1C")
static var RED := Color("#F2545B")
static var BLUE := Color("#3FA2F7")
static var GOLD := Color("#FFC531")
static var GRAY := Color("#B8A890")


static func shade(c: Color, f: float) -> Color:
	return Color(c.r * f, c.g * f, c.b * f, c.a)
