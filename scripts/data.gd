extends RefCounted
## Static content for Hidden Ones: The Vermilion Tide.
## Story, cast, six chapters, twenty-four pigment-tide boards and two endings.

const LevelData = preload("res://scripts/level_data.gd")

const LEVELS_PER_CHAPTER := 4
const TOTAL_LEVELS := 24
const OPEN_NEEDED := 4
const GRID := 7
const CELLS := 49

const STORE_COPY := {
	"tagline": "The river remembers in red.",
	"line": "A story-rich colour-flood mystery",
}

const CHARACTERS := {
	"vesper": {
		"name": "VESPER LYLE",
		"role": "Colour restorer · Ewan Lyle's daughter",
		"bio": "Twenty-nine. She learned pigment at her father's elbow in the Ossory works, then spent seven years restoring frescoes and church ceilings along the coast. In 1922 the inquiry named Ewan Lyle careless for the Madder Shed fire and buried him without a clear cause. A postcard painted in a red no living vat can make brought Vesper back to Mowbray Spit on the night of the Candlemas surge.",
		"coat": Color(0.30, 0.12, 0.13),
		"skin": Color(0.94, 0.80, 0.68),
		"hair": Color(0.23, 0.14, 0.11),
		"hat": Color(0.62, 0.46, 0.22),
		"color": Color(0.96, 0.50, 0.38),
	},
	"ambrose": {
		"name": "AMBROSE TULL",
		"role": "Master colourman · Officially lost in 1922",
		"bio": "Sixty-three. Tull Vermilion was his invention, and he could judge a vat by the ring its steam left on the rim. He taught Vesper how to read a colour as a record. The inquest says he drowned in the Madder Shed fire; for seven years he has lived below the works in the old cistern, keeping the Vermilion Register dry and his only lamp turned toward the river.",
		"coat": Color(0.16, 0.22, 0.20),
		"skin": Color(0.86, 0.72, 0.60),
		"hair": Color(0.72, 0.70, 0.64),
		"hat": Color(0.30, 0.24, 0.18),
		"color": Color(0.52, 0.84, 0.74),
	},
	"corinne": {
		"name": "CORINNE ASHBY",
		"role": "Forewoman of the works · Nell Ashby's sister",
		"bio": "Forty-one. She has kept the Ossory Colour Works alive on short shifts and unpaid overtime since the fire. Her younger sister Nell, nineteen, died on the cellar stair in 1922. Corinne signed the statement that blamed Ewan Lyle's lamp, because the Trust's man told her it was the only way the widows would see a penny. She has kept the gate, the keys and that signature ever since.",
		"coat": Color(0.15, 0.25, 0.34),
		"skin": Color(0.91, 0.76, 0.64),
		"hair": Color(0.34, 0.22, 0.15),
		"hat": Color(0.50, 0.40, 0.24),
		"color": Color(0.92, 0.78, 0.50),
	},
	"lucian": {
		"name": "LUCIAN VANE",
		"role": "Receiver for the Harbour Trust",
		"bio": "Forty-six. He arrived from the Trust's London office in 1922 with a ledger and a sealed order, and stayed to oversee the works on the Trust's behalf. He speaks softly, pays the widows on time and wants the Spit drained and sold for a new deep-water dock. Every road through the old tunnel mystery ends at his signature; every road out is blocked by a cheque.",
		"coat": Color(0.12, 0.14, 0.20),
		"skin": Color(0.88, 0.74, 0.62),
		"hair": Color(0.13, 0.12, 0.14),
		"hat": Color(0.06, 0.07, 0.10),
		"color": Color(0.70, 0.76, 0.92),
	},
}

const ENDINGS := {
	"print": {
		"title": "PRINT THE VERMILION",
		"sub": "Let the tide be read.",
		"body": "At 4:50 the Candlemas water reaches the sill, and Vesper pulls the press instead of the sluice. Twenty-four restored vats roll the Vermilion Register through the great cylinder, and the old tunnel mouth prints its confession across every sheet hung in the drying lofts: the sluice order of 1909, forty-eight names, and the signature that buried them. Corinne climbs the stair first and reads Nell's name aloud, then her own signed lie, then the exact sum the Trust paid her silence for. Ambrose Tull walks out into the dawn on his own feet and sets his ruined hands on the wet pages. Lucian Vane watches the wind carry copies toward the harbour and says nothing; by noon they are pasted on every warehouse wall on the Spit. The Crown opens the tunnel and finds the old seal broken from the inside, exactly where forty-eight men once tried to cut their way to air. Ewan Lyle is named a rescuer, not a careless man. The works reopens as a public colour press; Vesper mixes the first ink, a red made from rust and river, and paints one line on the gate: THE TIDE REMEMBERS.",
	},
	"seal": {
		"title": "DROWN THE REGISTER",
		"sub": "The vats keep what the river knows.",
		"body": "At 4:50 Vesper opens the vault sluice and lets the Candlemas surge take the register page by page. The pages bleed into the cistern until the whole pool is a red that no dyer can match. When the Trust inspectors arrive at dawn, they find a clean works, a dry ledger and forty-one hands ready to take the dock contract; Lucian Vane pays every widow before lunch and signs the deed before supper. Corinne keeps her job and her house, and Ambrose goes back below the works with one stolen leaf folded inside his shirt. Vesper is offered a month's wages to repaint the gate sign. She refuses the money and keeps the single leaf: one column of names, no orders, no proof — only the memory of what the water looked like when it carried them. The Spit survives a winter it could not have survived on the truth. The tunnel stays sealed; the vermilion tide comes back every Candlemas, and only the old cistern knows why it is that shade of red.",
	},
}

const CHAPTERS := [
	{
		"num": "I",
		"title": "The Oyster Gate",
		"room": "Mowbray Spit · Candlemas surge · 11:40 p.m.",
		"tint": Color(0.085, 0.095, 0.115),
		"accent": Color(0.86, 0.76, 0.56),
		"intro": [
			["narrator", "The last train drops you at Mowbray Spit in the rain, where the salt-spattered works stands over the estuary like a sealed letter. The Candlemas surge is expected at 4:50 a.m. and the tide is already climbing through the yard."],
			["vesper", "Seven years away, and the first thing I smell is still madder and iron. My father died under that roof. A postcard in a red I cannot mix arrived on Tuesday with his old key taped to the corner."],
			["corinne", "You must be Vesper Lyle. I kept the gate for your father, and then for the Trust, and now for nobody. The yard vats have begun to flood red, just like the month before the fire."],
			["vesper", "Then I am already late twice. Show me the first vat. I did not come back to watch the past stain my shoes."],
		],
		"choice": {
			"prompt": "On the gatehouse broadsheet, the first restored vat has printed a line of the old dye record: the works was built over the sealed Ossory tunnel, and the Trust wrote NO IMPROVEMENT against its depth. Your press sits beside it, and so does a wax-sealed lid for the vat.",
			"left": {
				"label": "PRINT THE FIRST LEAF",
				"desc": "Pin the wet page to the gatehouse press and let the rain print copies down the lane. Every worker will see it, and so will the Trust's factor before dawn.",
			},
			"right": {
				"label": "SEAL THE FIRST VAT",
				"desc": "Close the brass lid over the record and let the yard believe the red is only rust. The proof stays dry, and so does your promise to come quietly.",
			},
		},
		"outro": {
			"print": [
				["corinne", "You pin it up as carelessly as your father used to take keys from my ring. By morning every door on the Spit will carry the ghost of that page."],
				["narrator", "The leaf hangs in the rain, black letters running red at the edges. Somewhere deeper in the works, an old bell rings once, as if something below has heard its name."],
			],
			"seal": [
				["corinne", "You have your father's hands. He would have covered the vat too, and then have asked me difficult questions through the door."],
				["narrator", "You turn the lid until it bites. The red light under the workshop floor fades to a narrow seam, waiting below like a second pulse."],
			],
		},
	},
	{
		"num": "II",
		"title": "The Madder Shed",
		"room": "The Black Shed · 12:25 a.m.",
		"tint": Color(0.155, 0.070, 0.078),
		"accent": Color(0.90, 0.36, 0.32),
		"intro": [
			["narrator", "The Madder Shed is a charred ribcage open to the rain. Nine vats stand in a row, their copper rims warped by heat, and between them the floor keeps a thin red luminescence no fire could burn out."],
			["vesper", "They said my father's lamp fell into the madder vat. A lamp cannot fall into nine vats, yet the report had him careless in nine separate ways."],
			["lucian", "Miss Lyle. The Trust is prepared to be generous to Ewan's daughter. This shed is scheduled for draining in two days; whatever you think is written under it can be bought at a fair valuation."],
			["corinne", "He means the vat records. Every night this week the red tide has been rising in the old patterns, and every morning a new line appears on the black floor as if the fire wrote back."],
		],
		"choice": {
			"prompt": "Under the burned floor a soot-black cost book has surfaced, its covers fused to the stones. One entry reads: MADDER BOUGHT TWICE — THE SECOND ON THE TRUST'S ACCOUNT, THE NIGHT BEFORE THE FIRE. Vesper's portable press is in her bag, and Lucian Vane is watching from the doorway.",
			"left": {
				"label": "PRESS THE CHARRED PAGE",
				"desc": "Set the burnt ledger on the press and print it exactly as it is, soot and all. The second purchase will be on every wall before the Trust can call it a forgery.",
			},
			"right": {
				"label": "BURY THE ASHES",
				"desc": "Slide the cost book back into a dry vat and seal the shed behind you. A burnt ledger is easy to dismiss; better to let Vane think you have found nothing at all.",
			},
		},
		"outro": {
			"print": [
				["lucian", "You print a dead man's expense book and call it a scandal. The Trust's name is not written on that page. Only mine, and I was the one who cut the cheque."],
				["vesper", "Then you have just told me it was your cheque. I would have wondered about that all night."],
			],
			"seal": [
				["lucian", "Quiet. Good. You will find the Trust pays honestly for quiet. Your father never understood that the fire was cheaper for everyone than the truth."],
				["narrator", "He leaves a card on the warped copper rim. The red glow hides under your palm, sealed and still warm."],
			],
		},
	},
	{
		"num": "III",
		"title": "The Drying Lofts",
		"room": "The Long Line · 1:10 a.m.",
		"tint": Color(0.14, 0.115, 0.085),
		"accent": Color(0.95, 0.72, 0.38),
		"intro": [
			["narrator", "Cloth hangs in the drying lofts like a fleet of pale ghosts. Every sheet bears the blurred mark of a vat; as the pigment tide climbs, the lines under the cloths sharpen into words written seven years ago."],
			["corinne", "Nell worked the lines with me. She was nineteen, and she had just dyed her wedding apron in Tull Vermilion. That is it, on the far line, with the burn up one side."],
			["vesper", "The pattern says she died on the cellar stair. The report says the stair was empty until the roof fell. Both can't be true."],
			["corinne", "I signed a paper that night. Mr. Vane said a careless workman made an accident, and accidents paid widows. I wrote your father's name with my own hand so that nine women could eat. Nell's apron is still hanging there."],
		],
		"choice": {
			"prompt": "On the back of Nell's apron, in colour fixed before the fire, a line reads: Sluice gate ordered shut at 11:52. Corinne's signed statement hangs beside it, naming Ewan Lyle as the cause. The line is lit red from below; the press lever is within Vesper's reach.",
			"left": {
				"label": "PIN IT TO THE LINE",
				"desc": "Hang Corinne's signed statement beside Nell's apron for every worker on the shift to see. It will shame her publicly, and it will make the lie impossible to hide from the widows she paid.",
			},
			"right": {
				"label": "FOLD IT INTO THE SHROUD",
				"desc": "Take the signature down and wrap Nell's apron around it. Corinne will never be shamed by it, and Vesper will carry its weight instead.",
			},
		},
		"outro": {
			"print": [
				["corinne", "I will not forgive you for that. I will not ask you to. But the women who took my money from the Trust will see the price written next to my name, and that is more honest than I deserve."],
				["narrator", "The wet statement swings on the line like a second apron. In the loft below, something knocks twice on a pipe — slow, deliberate, human."],
			],
			"seal": [
				["corinne", "You are not your father, Vesper. He would have made me speak. You have chosen to carry it for me, and I do not know yet if that is kinder or just another kind of silence."],
				["narrator", "You fold the two cloths together. The mark of the sluice order glows through the weave in the shape of a stairwell."],
			],
		},
	},
	{
		"num": "IV",
		"title": "The Colour Vault",
		"room": "The Vermilion Register · 2:00 a.m.",
		"tint": Color(0.070, 0.095, 0.155),
		"accent": Color(0.62, 0.74, 0.92),
		"intro": [
			["narrator", "The Colour Vault is cut into the estuary wall, its floor below the waterline. Twenty-four old vats sit in a ring around a great iron press, each holding a different hue, each labelled with a year."],
			["vesper", "These are not dye vats. This is a register, and the colours are the pages. Each vat is charged with a year of water levels, in dye that won't fade."],
			["ambrose", "You always did read a stain faster than a printed page. Look to the speaking tube, Vesper. I have been knocking on it for seven years, and you are the first to knock back."],
			["vesper", "Ambrose? They said you drowned in the fire. The register says the sluice was shut at 11:52 — before the light was seen. You kept the page that proves it."],
		],
		"choice": {
			"prompt": "The great iron press stands beside the register, its type-bed waiting. A second pipe leads upstairs to the Trust's office, and the register's key is warm in Vesper's palm. The record can be printed for the morning or locked away in the Trust's own vault.",
			"left": {
				"label": "TURN THE VAULT PRESS",
				"desc": "Unlock the press and pull a wet proof from the register's first twelve pages. It will smell of iron and freshwater, and the Trust will hear the gears turning above.",
			},
			"right": {
				"label": "LOCK THE REGISTER",
				"desc": "Close the register and turn the Trust's own key in it. Let the evidence rest one hour more in their vault, where no one will think to look for it.",
			},
		},
		"outro": {
			"print": [
				["ambrose", "The first proof has gone upstairs on the dumbwaiter. Vane will read it before the water makes up his mind. Good. I have spent seven years waiting for someone in this family to stop being careful."],
				["narrator", "The press falls silent. On the speaking tube, three knocks answer—someone above has heard the machine, and is coming down."],
			],
			"seal": [
				["ambrose", "Locked in their own vault. That is the first joke I have heard in seven years. Now listen: the water will be in the cellar by four, and you will have to choose whether to drown the key with it."],
				["narrator", "The register settles into the dark with a sound like a held breath. Above, a door opens; the Trust's footsteps start down."],
			],
		},
	},
	{
		"num": "V",
		"title": "The Cistern",
		"room": "Below the works · 3:15 a.m.",
		"tint": Color(0.055, 0.125, 0.125),
		"accent": Color(0.42, 0.84, 0.74),
		"intro": [
			["narrator", "The cistern is a cathedral of brick and black water. Ambrose Tull sits on a dry ledge beneath a single burning lamp, a white beard, burnt hands, and seven years of tide lines climbed around his waist."],
			["ambrose", "Ewan did not let the lamp fall. He went through the cellar to open the sluice so the night crew could reach the stairs, and your Trust's man had already chained the wheel from above. Your father died trying to undo another man's lock."],
			["vesper", "And the forty-eight? The tunnel depths in the record—the Trust says it was abandoned empty."],
			["ambrose", "It was never empty. They closed the sluice on forty-eight men in 1909, and then built this dye works over the sealed tunnel so no one would ask why the ground sweated red. The water we dye with has been through their graves. The Trust's whole fortune is a burial that never ended."],
		],
		"choice": {
			"prompt": "Above, Vane's lantern sweeps the cistern stair. Ambrose holds out the register's master key; the speaking tube runs to every workroom on the Spit, and a side drain carries anything small enough toward the estuary and the harbour inspector's moored launch.",
			"left": {
				"label": "READ IT INTO THE TUBE",
				"desc": "Open the speaking tube and read the tunnel order aloud, name by name, hour by hour. Every workroom will hear it, and Vane will know the secret has left his hands.",
			},
			"right": {
				"label": "PASS IT HAND TO HAND",
				"desc": "Send the sealed register through the side drain toward the harbour launch. No one will hear a word tonight, and no paper will be left where Vane can burn it.",
			},
		},
		"outro": {
			"print": [
				["lucian", "You have a gift for making a private settlement impossible. Do you know how many men on this Spit depend on the Trust's dock contract? I am offering them a harbour. You are offering them a ghost story."],
				["narrator", "The speaking tube carries your voice back to you from every room above, multiplied into a thin chorus. The water rises past the cistern ring."],
			],
			"seal": [
				["ambrose", "There it goes, slow as a funeral barge. The inspector will have it before the launch weighs anchor. And Vane will not know whether to chase it or drown us."],
				["narrator", "The little drain swallows the packet. Above, the lantern pauses, turns toward the stairs. The water makes a soft sound, like a page turning."],
			],
		},
	},
	{
		"num": "VI",
		"title": "The Vermilion Tide",
		"room": "Candlemas high water · 4:38 a.m.",
		"tint": Color(0.18, 0.055, 0.060),
		"accent": Color(1.00, 0.42, 0.30),
		"intro": [
			["narrator", "The last four vats stand on the top gallery with the estuary below them, red and breathing. Every restored chamber is pouring its colour into the central channel, and the whole works glows like a pressed wound."],
			["vesper", "Four vats left. The tide reaches the gallery at 4:50. After that the cellar belongs to the river, and whatever the Trust wants will be under six feet of water."],
			["lucian", "There is still time to sign the works over clean. The press is destroyed, the register stays in my vault, and nobody's father has to be called a hero just to make a dock possible."],
			["ambrose", "Your press is not destroyed, Vesper. It sits in the last vat ring. The water will carry the ink; the press only needs a hand to pull the lever. It will be the first honest thing this building has printed."],
		],
		"choice": {
			"prompt": "4:50 is minutes away. The great press lever stands beside the vat ring; the sluice wheel that floods the vault stands beside it. One pulls the whole Vermilion Register into print and out across the Spit. The other pulls the river down over the record forever.",
			"left": {
				"label": "PRESS THE VERMILION",
				"desc": "Pull the press lever and let the Candlemas water carry twenty-four years of ink over every wall on Mowbray Spit. The truth will be public, loud and unstoppable.",
			},
			"right": {
				"label": "DROWN THE REGISTER",
				"desc": "Turn the sluice wheel and let the river take the register page by page. The works will keep its contract, the widows their pensions, and only the water will remember.",
			},
		},
		"outro": {
			"print": [
				["corinne", "I will read Nell's name at the stair. Then I will read mine under it, the whole of it. For once, let the ledger be the only thing that stays dry."],
				["narrator", "The lever drops. The last vat rolls red into the channel, and the press begins to move with the whole river behind it."],
			],
			"seal": [
				["ambrose", "Seven years of keeping, and I will carry one page out under my coat. A beginning, then, not an ending. Even drowned paper leaves a colour on the body."],
				["narrator", "The wheel turns easily, the way a thing does when it has been waiting. The river lifts its red hand over the vault and closes it softly."],
			],
		},
	},
]

const LEVEL_AFTER = [
	"With three floods the gatehouse vat goes red all the way to its rim — a greeting in the colour of old warning. Something below answers with a muffled knock.",
	"The last corner gives way and the tide goes whole. On the wet boards under the drain, a line of letters appears that cannot be run from any faucet in the yard.",
	"Every shell in the yard bucket turns the same sudden red. Corinne crosses herself with a dyer's hand and whispers that the vat has not done this since the fire.",
	"The postcard in your pocket grows warm. When you lift it to the lamp, its red surface has split into a map of cellars no plan of the works ever showed.",
	"The shed groans as nine warped vats run red together. Soot lifts off the floor in a single black sheet, uncovering the ledgers the fire was meant to erase.",
	"The cost book opens to a page of figures, and the second entry is signed with initials you have seen on a cheque only an hour ago. There is the Trust's shadow.",
	"The red tide clears from the ninth vat and leaves a single word burned into the brick: CARELESS. It is not in your father's hand. It is the careful hand of a clerk.",
	"Behind the burn, a charred staircase leads up toward the drying lofts, where pale cloth moves in the wind like a crowd deciding whether to speak.",
	"The long line of cloth sharpens in the red light. Each sheet carries a line of record, and the lines are climbing upward, one vat for every year the Trust has owned this ground.",
	"A cloth with a wedding hem falls into your hands. The burn on one side is shaped like a handprint holding a door against the smoke.",
	"Corinne's signature runs clear across the cloth, small and neat beside the apron. It looks like the writing of a woman who was trying not to shake.",
	"Behind the apron the dark reveals a stairway only one wall wide. On the landing below, a speaking tube glints in a red line of wet light.",
	"The last lock yields with a sigh of rust and lake water. The vault door swings inward to a round room like the inside of a drum.",
	"Amber and glass glow on every shelf. The years are stored in colour: 1919 in ochre, 1921 in indigo, 1922 in a red that has never once faded.",
	"Three deliberate knocks run down the speaking tube and enter the room like a person. A voice you have not heard in seven years says your name very gently.",
	"Twenty-four vats turn as one and the iron press shudders awake. On its bed lies the first clean page the register has ever produced.",
	"A narrow brick stair descends into a cistern where one lamp burns against the eaves. The wall above it is marked with seven years of water in seven different colours.",
	"From the cistern you can hear the whole works above: pumps, pipes, and the footsteps of a man walking quickly toward the stair.",
	"Ambrose lays a trembling finger on a line of recorded hours. Sluice gate ordered shut, 11:52. The rest of the page has been kept dry for seven years.",
	"A second record lies beneath the first: forty-eight names and one tunnel depth, crossed by a Trust stamp dated 1909, the year they say the tunnel was empty.",
	"Vesper climbs to the gallery with her hands stained red and her father's name restored to her. The top vats turn in the dark like four lamps waiting for a switch.",
	"Three vats left. Every room on the Spit now shows a different hue of the truth, and the water has reached the bottom step.",
	"One vat left. The Candlemas tide is over the second landing; the press lever and the sluice wheel stand side by side, wet with spray.",
	"The final vat spins red. The whole register is awake, every year running together into a single bright river that only waits to be sent somewhere.",
]

const LEVEL_STORY = [
	{"name": "First Tide", "cast": ["vesper", "corinne"], "line": ["narrator", "The gatehouse vat is already full of a red that breathes under the rain. One corner of it glows like a coal and keeps the shape of your father's old key."]},
	{"name": "The Gatehouse Vat", "cast": ["vesper", "corinne"], "line": ["corinne", "The red has been climbing since Tuesday's post. I thought it was rust. Then you walked in with that key, and it climbed faster."]},
	{"name": "Oyster Shells", "cast": ["vesper", "ambrose"], "line": ["narrator", "Oyster shells pave the yard edge, and under the lamp their inner faces glow the same vivid red as the vat, as if the tide has been painting the Spit for years."]},
	{"name": "The Dyer's Postcard", "cast": ["vesper", "corinne"], "line": ["vesper", "This colour is Tull Vermilion if it came from the works, but the postcard was sent from no town I know. My father taught me one rule: a pigment always tells where it has been."]},
	{"name": "Black Rafters", "cast": ["vesper", "lucian"], "line": ["narrator", "The burned rafters rise like ribs. Rain falls through the roof and hits nine glowing vats, and every drop comes up stained the same deep red."]},
	{"name": "Charred Cost Book", "cast": ["vesper", "lucian"], "line": ["lucian", "The fire closed the shed for six months. The Trust lost money, Miss Lyle. I paid the widows from my own account, whatever you may have read on the door."]},
	{"name": "Ewan's Name", "cast": ["vesper", "lucian"], "line": ["lucian", "Your father was a good foreman with one careless habit: he carried an open lamp where a dyer keeps a closed one. The inquest found it. The Trust only accepted the finding."]},
	{"name": "The Receiver's Card", "cast": ["vesper", "corinne"], "line": ["corinne", "He leaves his card on every ruined thing in this yard. I have found it under the tea caddy, inside the till, and once in Nell's apron pocket."]},
	{"name": "Cloth and Wind", "cast": ["vesper", "corinne"], "line": ["narrator", "The loft is flooded with pale cloth. As the vat tide rises below, the cloths lift at once so the words beneath them stand out in red."]},
	{"name": "The Long Line", "cast": ["vesper", "corinne"], "line": ["corinne", "Each cloth is a year from the register. When the colour climbs, the record shows through. I never had the nerve to read past 1922."]},
	{"name": "Nell's Apron", "cast": ["vesper", "corinne"], "line": ["corinne", "She hemmed it herself for the wedding. The burn is on the side that faced the stair, because she turned and held the door for the others."]},
	{"name": "Her Signature", "cast": ["vesper", "corinne"], "line": ["vesper", "This is your hand on the inquest statement. You wrote Ewan Lyle's name on the same line the Trust used to bury him."]},
	{"name": "The Dead Lock", "cast": ["vesper", "ambrose"], "line": ["narrator", "The Colour Vault door is set in the estuary wall. Red water seeps from under it, thin as a thread and warm as breath."]},
	{"name": "Amber and Glass", "cast": ["vesper", "ambrose"], "line": ["vesper", "Every shelf is full of jars, and every jar is a year. I have restored colours in six counties and I have never seen a history held in pigment like this."]},
	{"name": "The Speaking Tube", "cast": ["vesper", "ambrose"], "line": ["ambrose", "I knew your knock by the first night. You always hit the same spot twice, then waited. Seven years, Vesper, and you remembered."]},
	{"name": "Vermilion Register", "cast": ["vesper", "ambrose"], "line": ["ambrose", "The register records water levels from the old tunnel gauge. The dye that holds them cannot be bleached by chlorine, time or a clerk's wish."]},
	{"name": "Under the Works", "cast": ["vesper", "ambrose"], "line": ["narrator", "The cistern opens below the vault like a second building. Its bricks are lined in seven years of red rings, one for every tide Ambrose has survived in the dark."]},
	{"name": "Seven Years Dark", "cast": ["vesper", "ambrose"], "line": ["ambrose", "I did not hide only for my life. I hid because he was still careless with fire, and I was the only living page left."]},
	{"name": "The Sluice Order", "cast": ["vesper", "ambrose"], "line": ["ambrose", "At 11:52 someone high above the cellar ordered the sluice shut. At 11:54 Ewan put his shoulder to the wheel. At 11:56 the fire took the stair. Nell held the door."]},
	{"name": "Forty-Eight Names", "cast": ["vesper", "ambrose"], "line": ["vesper", "Forty-eight men in 1909. The whole works is built on the sealed tunnel, and the red we dye with has been through their graves. Lucian Vane knows every name."]},
	{"name": "Candlemas Water", "cast": ["vesper", "lucian"], "line": ["narrator", "The top gallery shakes. Below, red water climbs the last steps; above, the Trust's lantern turns in the stairwell like the eye of a lighthouse."]},
	{"name": "The Last Vat", "cast": ["vesper", "lucian"], "line": ["lucian", "The Trust's dock will employ every hand on this Spit for thirty years. Think of them, not of a skeleton in a sealed room."]},
	{"name": "4:50", "cast": ["vesper", "ambrose"], "line": ["vesper", "It is 4:41. Ten minutes, and the Candlemas tide will choose for us. I would rather choose first."]},
	{"name": "The Vermilion Tide", "cast": ["vesper", "ambrose"], "line": ["narrator", "The last vat rolls full of red. Twenty-four chambers glow beneath the estuary, and the great press waits with its iron mouth open like a witness."]},
]


static func chapter(index: int) -> Dictionary:
	return CHAPTERS[clampi(index, 0, CHAPTERS.size() - 1)]


static func level(ci: int, li: int) -> Dictionary:
	var g := clampi(ci * LEVELS_PER_CHAPTER + li, 0, TOTAL_LEVELS - 1)
	var story: Dictionary = LEVEL_STORY[g]
	var raw: Dictionary = LevelData.LEVELS[g]
	return {
		"index": g,
		"number": int(raw["number"]),
		"name": str(story["name"]),
		"cast": story["cast"],
		"line": story["line"],
		"after": LEVEL_AFTER[g],
		"grid": raw["grid"],
		"solution": raw["solution"],
		"par": int(raw["par"]),
	}


static func scene(ci: int, li: int) -> Dictionary:
	return level(ci, li)


static func speaker_name(sid: String) -> String:
	if sid == "narrator":
		return "THE VERMILION TIDE"
	if CHARACTERS.has(sid):
		return str(CHARACTERS[sid]["name"])
	return sid.to_upper()


static func speaker_color(sid: String) -> Color:
	if CHARACTERS.has(sid):
		return CHARACTERS[sid]["color"]
	return Color(0.96, 0.50, 0.38)