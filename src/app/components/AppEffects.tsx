import { useEffect } from "react"
import { settings } from "../../engine/settings"
import { useObserver } from "@tsukiweb/common/utils/Observer"
import { isFontAvailable, loadGoogleFont } from "@tsukiweb/common/utils/fonts"
import { DEFAULT_GAME_FONT } from "@tsukiweb/common/utils/settings"
import { strings } from "translation/lang"
import { useArrowNavigation } from "@tsukiweb/common/hooks"
import { menuKeyMap } from "features/game/utils/keybind"
import { isLocalMediaBase } from "remake/mediaBase"

type Props = {
	children: React.ReactNode
}

const REMASTER_DEFAULT_FONT_STACK = '"Source Han Serif SC", "Noto Serif SC", "Songti SC", "STSong", "SimSun", Georgia, serif'

const AppEffects = ({ children }: Props) => {
	useObserver(font => {
		const root = document.documentElement
		if (!font || font === DEFAULT_GAME_FONT) {
			root.style.setProperty('--game-font', REMASTER_DEFAULT_FONT_STACK)
			return
		}
		root.style.setProperty('--game-font', font)
		if (!isLocalMediaBase() && !isFontAvailable(font, strings.disclaimer.join('')))
			loadGoogleFont(font)
	}, settings, "gameFont")
	useArrowNavigation(menuKeyMap)

	// Load saved font on startup (skip external Google Fonts requests in 100% offline local mode)
	useEffect(() => {
		if (!isLocalMediaBase() && settings.gameFont && settings.gameFont !== DEFAULT_GAME_FONT) {
			if (!isFontAvailable(settings.gameFont, strings.disclaimer.join('')))
				loadGoogleFont(settings.gameFont)
		}
	}, [])

	return children
}

export default AppEffects