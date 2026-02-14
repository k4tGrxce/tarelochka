local FormattingUtils = {}
FormattingUtils.sec = 1
FormattingUtils.min = 60
FormattingUtils.hour = 3600
FormattingUtils.day = 86400
FormattingUtils.week = 604800

FormattingUtils.timePatterns = {
	s = FormattingUtils.sec,
	second = FormattingUtils.sec,
	seconds = FormattingUtils.sec,
	m = FormattingUtils.min,
	minute = FormattingUtils.min,
	minutes = FormattingUtils.min,
	h = FormattingUtils.hour,
	hour = FormattingUtils.hour,
	hours = FormattingUtils.hour,
	d = FormattingUtils.day,
	day = FormattingUtils.day,
	days = FormattingUtils.day,
	w = FormattingUtils.week,
	week = FormattingUtils.week,
	weeks = FormattingUtils.week,
}

FormattingUtils.caseInsensitiveRegexCache = {}

FormattingUtils.defaultSuffixes = {
	"K",
	"M",
	"B",
	"T",
	"Qd",
	"Qt",
	"Sx",
	"Sp",
	"Oc",
	"No",
	"Dc",
	"Udc",
	"Ddc",
	"Tdc",
	"Qdc",
	"Qnd",
	"Sxd",
	"Spd",
	"Ocd",
	"Nvd",
	"Vg",
	"Uvg",
	"Dvg",
	"Tvg",
	"Qvg",
	"Qnv",
	"Sxv",
	"Spv",
	"Ocv",
	"Nvv",
	"Tg",
	"Utg",
	"G",
}

--/ /-----------------------------------------------/ /--

function FormattingUtils.capitalize(s: string): string
	return string.upper(string.sub(s, 1, 1)) .. string.sub(s, 2)
end

function FormattingUtils.trim(s: string, regex: string?): string
	if regex == nil then
		regex = "%s*"
	end
	local _s = s
	local _arg0 = `^{regex}(.-){regex}$`
	return (string.match(_s, _arg0))
end

function FormattingUtils.createCaseInsensitiveRegex(
	strings: { string }
): { string }
	if FormattingUtils.caseInsensitiveRegexCache[strings] ~= nil then
		return FormattingUtils.caseInsensitiveRegexCache[strings]
	end

	local escapedStrings = {}
	for _, s in strings do
		local pattern = string.gsub(s, "%a", function(c)
			local _arg0 = string.upper(c)
			local _arg1 = string.lower(c)
			return string.format("(%s%s)", _arg0, _arg1)
		end)
		table.insert(escapedStrings, pattern)
	end

	local fullRegex = table.concat(escapedStrings, "|")
	FormattingUtils.caseInsensitiveRegexCache[strings] = fullRegex

	return fullRegex
end

FormattingUtils.createCaseInsensitiveRegex(FormattingUtils.defaultSuffixes)

return table.freeze(FormattingUtils)
