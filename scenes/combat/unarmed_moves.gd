extends RefCounted
## Original frame-data approximation, measured in 60 Hz physics ticks.
## name, startup, active, whiff recovery, hit recovery, damage, stun,
## hitbox (facing right), launch direction, base force, force per damage,
## startup/active movement, hitstop. Public move categories, not copied assets.
const MOVES := {
	"nlight": ["Neutral light", 6, 5, 12, 7, 11.0, 17, Rect2(7,-19,32,30), Vector2(1,-0.20), 230.0, 2.2, Vector2(70,0), 3],
	"slight": ["Side light", 9, 6, 17, 10, 15.0, 23, Rect2(7,-20,47,32), Vector2(1,-0.40), 320.0, 2.7, Vector2(290,0), 4],
	"dlight": ["Down light", 8, 5, 17, 8, 12.0, 24, Rect2(4,-5,44,25), Vector2(0.55,-1), 280.0, 1.7, Vector2(210,0), 4],
	"nair": ["Neutral air", 7, 7, 13, 8, 13.0, 20, Rect2(-25,-43,50,35), Vector2(0.25,-1), 300.0, 2.2, Vector2(35,-65), 3],
	"sair": ["Side air", 10, 7, 17, 10, 16.0, 24, Rect2(4,-22,50,36), Vector2(1,-0.28), 365.0, 3.0, Vector2(250,0), 4],
	"dair": ["Down air", 9, 8, 16, 9, 14.0, 22, Rect2(1,2,36,42), Vector2(0.65,1), 305.0, 2.7, Vector2(115,210), 4],
	"nheavy": ["Neutral heavy", 14, 7, 24, 16, 23.0, 31, Rect2(-9,-55,53,60), Vector2(0.45,-1), 470.0, 3.9, Vector2(90,0), 6],
	"sheavy": ["Side heavy", 17, 8, 28, 18, 26.0, 34, Rect2(5,-25,61,43), Vector2(1,-0.32), 520.0, 4.4, Vector2(360,0), 6],
	"dheavy": ["Down heavy", 16, 8, 25, 17, 24.0, 30, Rect2(-38,-6,76,28), Vector2(1,-0.70), 460.0, 3.8, Vector2(0,0), 6],
	"recovery": ["Recovery", 10, 12, 21, 13, 18.0, 28, Rect2(-20,-49,40,48), Vector2(0.28,-1), 450.0, 3.1, Vector2(75,-710), 5],
	"pound": ["Ground pound", 12, 30, 24, 15, 22.0, 32, Rect2(-20,3,40,48), Vector2(0.12,1), 500.0, 4.0, Vector2(0,980), 6]
}
static func select(ground: bool, heavy: bool, axis: float, vertical: float) -> String:
	if not ground:
		if heavy:
			return "pound" if vertical > 0.0 else "recovery"
		return "dair" if vertical > 0.0 else ("nair" if vertical < 0.0 or is_zero_approx(axis) else "sair")
	if heavy:
		return "dheavy" if vertical > 0.0 else ("nheavy" if vertical < 0.0 or is_zero_approx(axis) else "sheavy")
	return "dlight" if vertical > 0.0 else ("nlight" if vertical < 0.0 or is_zero_approx(axis) else "slight")
