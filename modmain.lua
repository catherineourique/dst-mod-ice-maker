Assets = {
    Asset("ATLAS", "images/inventoryimages/icemaker.xml"),
    Asset("IMAGE", "images/inventoryimages/icemaker.tex"),
}

PrefabFiles =
{
    "icemaker",
}


AddRecipe("icemaker",
	{
		GLOBAL.Ingredient("transistor", 2),
		GLOBAL.Ingredient("heatrock", 1),
		GLOBAL.Ingredient("ice", 5),
	},
	GLOBAL.RECIPETABS.SCIENCE,
	GLOBAL.TECH.SCIENCE_TWO,
	"icemaker_placer", -- placer
	1.5, -- min_spacing
	nil, -- nounlock
	nil, -- numtogive
	nil, -- builder_tag
	"images/inventoryimages/icemaker.xml", -- atlas
	"icemaker.tex" -- image
)


GLOBAL.STRINGS.NAMES.ICEMAKER = "Ice Maker"
GLOBAL.STRINGS.RECIPE_DESC.ICEMAKER = "So cool!"
GLOBAL.STRINGS.CHARACTERS.GENERIC.DESCRIBE.ICEMAKER = "So cool!"
