extends RefCounted
# The sound effects of the Self Study activities, numbered as in the original (0 to 122) and looked up in ecdp-rust.
# DONE: played when the step with this hint is done, BEGIN: when it begins. "picture|hint" and "activity|hint" go before the hint alone.
# A number plays at once; a list holds [frame, sound] pairs of 1/60 s each.

const OK = 8
const FINISH = 12
const DRIP = 0x1b # food held above the oil

const DONE = {
	# prep table
	"Tap the handle to close the steamer":0x3e, "Tap the handle to open the steamer":0x3f, "Tap the red button":0x40,
	"Put mustard on the bun":0x43, "Put ketchup on the bun":0x42, "Squeeze the sauce onto the bun":0x44,
	"Tap the tray to close it":0x6c, "Tap the box to close it":0x47, "Tap the sandwich to wrap it":0x45, "mcteri|Tap the sandwich to wrap it":0x46,
	# holding cabinet
	"Tap the CBAC timer":0x6b, "Tap the FISH timer":0x6b, "Tap the EGG timer":0x6b, "Tap the MUFF timer":0x6b, "Tap the SAUS timer":0x6b,
	"Tap the 10:1 timer":0x6b, "Tap the 4:1 timer":0x6b, "Tap the TERI timer":0x6b,
	"Slide the tray into the empty CBAC shelf":0x6d, "Slide the tray into the empty MUFF shelf":0x6d, "Slide the tray into the cabinet":0x6d,
	"Slide the tray into the empty FISH shelf":0x2f, "Slide the tray into the empty SAUS shelf":0x6c, "Slide the tray into the empty 10:1 shelf":0x6c,
	"Slide the tray into the empty 4:1 shelf":0x6c, "Slide the tray into the empty TERI shelf":0x6c,
	# friers
	"Put the fish portion into the basket":0x2a, "Lower the basket into the oil":0x2b, "Tap the switch below the vat":0x0f,
	"fish|Tap Fast Forward":0x2c, "Press the basket to lift it, and keep holding":0x2c, "Hang the basket on the left":0x28, "Hang the basket above the vat":0x13,
	"Drag the hashbrowns into the basket":[[15,0x27],[30,0x27],[45,0x27],[60,0x27],[75,0x27],[90,0x27],[105,0x27],[120,0x27]],
	"Lower into the right side of the vat":0x23, "Tap the far right timer":0x0f, "hash|Tap Fast Forward":0x24, "hash|Tap the flashing timer":0x18,
	"Start the holding timer":0x14, "Tip the basket into the left tray":0x25, "Hang the basket on the bar":0x13,
	"Pull the tongs down":0x26, "Place the hashbrown at the back of the rack":0x27,
	# egg cooker
	"Tap the knob to open the lid":0x53, "Tap the knob to close the lid":0x4c, "Spray oil into the rings":[[28,0x5b],[100,0x5b],[172,0x5b]],
	"Crack an egg into a ring":[[0,0x4d],[36,0x4e]], "Pour water into the lid":0x55, "Tap the button to start the timer":0x4f,
	"egg|Take out a tray":[[0,0x50],[30,0x52],[90,0x51]], "Tap the handle to lift the rings":0x4b, "Slide the turner under an egg":0x54,
	# muffin toaster
	"m_shut|Tap the knob on the left":0x57, "m_tray|Tap the knob on the left":0x56,
	"Pull the handle down":0x59, "Pull the handle down again":0x59, "Push the plate up into the slot":0x58, "Push the plate into the lower slot":0x58,
	"Push the plate back up one slot":0x58, "Lift the plate to the top":0x58, "muf|Take out a tray":0x5a, "Spray oil from the right muffin":[[28,0x5c],[92,0x5c],[156,0x5c]],
	# grill
	"Tap the green button to raise the grill plate":0x30, "Tap the green button to lower the grill plate":0x31,
	"Put the tray at the front left of the grill":[[0,0x30],[0,0x32]]
}

const BEGIN = {
	"Slide the basket left to the frier":0x29, "Slide the empty basket left to the frier":0x29, "Tap the flashing switch":0x11,
	"h_freezer|Slide basket to the right.":0x22, "hash|Tap the flashing timer":0x11, "Tap the handle to open the steamer":0x41
}

# laying the patties down, the turner under a patty, the stack into the tray
const GRILL = {"sau":[0x3a,0x3b,0x3c],"ten":[0x34,0x35,0x36],"four":[0x34,0x35,0x36],"teri":[0x37,0x38,0x39]}

# letting a packed sandwich slide off
const FLICK = {"cheese":0x48,"filet":0x48,"emc":0x48,"mcteri":0x49,"big":0x4a,"qp":0x4a,"dq":0x4a}

# the French fries, by the step that begins
const FRIES = {"lower":0x17,"fast":0x0f,"clock":0x19,"shake":0x10,"lift":0x18,"resume":0x17,"finish_clock":0x19,"alarm":0x11,"drain":0x0f,
	"tip":0x14,"dump":0x1c,"right":0x13}

static func at(table,state,s):
	var hint = s.get("hint","")
	if hint.ends_with("tray to open it"):
		return [[0,0x6d]] if table==DONE else []
	var found = table.get(s.get("img","")+"|"+hint,table.get(state+"|"+hint,table.get(hint,[])))
	return found if found is Array else [[0,found]]
