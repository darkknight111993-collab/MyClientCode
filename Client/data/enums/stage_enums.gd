# AUTO-GENERATED from ca_list_of_enums.json. DO NOT EDIT MANUALLY.

class_name StageEnums
extends RefCounted

# Server channel categories displayed in CSelectServerStage.
enum EChannelType {
	CHANNEL_NOVICE = 0, # Beginner channel (SelectServerStage/CH_ChBar_Novice)
	CHANNEL_FREE = 1, # Free / open channel (SelectServerStage/CH_ChBar_Free)
	CHANNEL_LADDER = 2, # Ranked Ladder channel (SelectServerStage/CH_ChBar_Ladder)
	CHANNEL_EVENT = 3, # Event channel (SelectServerStage/CH_ChBar_Event)
	CHANNEL_SPECIAL = 4, # Special mode channel (SelectServerStage/CH_ChBar_Special)
	CHANNEL_HIDDEN_CATCH = 5, # Hidden Catch channel (SelectServerStage/CH_GameMode_Normal_HC)
	CHANNEL_LOBBY_SQUARE = 6, # Social Square channel (SelectServerStage/CH_Img_LobbySquare)
}

# Match lifecycle states driven inside CGameStage.
enum EGameRoundState {
	ROUND_INTRO = 0, # Ready / countdown intro (Wave/GameStart_0)
	ROUND_PLAYING = 1, # Active match gameplay (Wave/TimerGo)
	ROUND_SUDDEN_DEATH = 2, # Hurry-up / falling blocks phase (Wave/HurryUp)
	ROUND_RESULT = 3, # Win / Lose / Draw result screen
}

# Waiting room status displayed in CLobbyStage room list and managed in CPrepareStage.
enum ERoomState {
	ROOM_WAITING = 0, # Open room waiting for players to ready up
	ROOM_PLAYING = 1, # Match currently in progress
	ROOM_FULL = 2, # All player slots occupied (up to 8)
	ROOM_LOCKED = 3, # Password-protected room
}

# Client screen / stage identifiers corresponding to CStage subclasses.
enum EStageId {
	STAGE_LOGIN = 0, # CLoginStage — account login
	STAGE_SELECT_SERVER = 1, # CSelectServerStage — server/channel select
	STAGE_LOBBY = 2, # CLobbyStage — room list lobby
	STAGE_PREPARE = 3, # CPrepareStage — pre-match room
	STAGE_GAME = 4, # CGameStage — active match
	STAGE_SQUARE = 5, # CSquareStage — social plaza
	STAGE_LOBBY_SQUARE = 6, # CLobbySquareStage — lobby social plaza
	STAGE_SLOT = 7, # CSlotStage — slot minigame
	STAGE_EXCHANGE = 8, # CExchangeStage — item exchange
	STAGE_MAGIC_BOOK_MARKET = 9, # CMagicBookMarketStage — magic book market
	STAGE_USER_MARKET = 10, # CUserMarketStage — user marketplace
	STAGE_CREDIT = 11, # CCreditStage — game credits
	STAGE_SESSION = 12, # CSessionStage — session transition
	STAGE_CHAT = 13, # CChatStage — chat screen
	STAGE_CHATTING = 14, # CChattingStage — active chat room
	STAGE_HIDDEN_CATCH_PREPARE = 15, # CHiddenCatchPrepareStage — multiplayer Hidden Catch room
	STAGE_HIDDEN_CATCH_SINGLE_PREPARE = 16, # CHiddenCatchSinglePrepareStage — solo Hidden Catch setup
	STAGE_HIDDEN_CATCH_GAME = 17, # CHiddenCatchGameStage — active Hidden Catch game
}

# Four-state sprite visual mode used by CUIButton controls.
enum EUIButtonState {
	BTN_NORMAL = 0, # Default resting frame
	BTN_HOVER = 1, # Mouse cursor over button bounds
	BTN_PRESSED = 2, # Left mouse button pressed on control
	BTN_DISABLED = 3, # Inactive / non-clickable state
}

# Widget family identifiers mapped by c_to_ui_xml for CUIDialog child controls.
enum EUIControlType {
	UI_DIALOG = 0, # CUIDialog
	UI_PANEL = 1, # CUIPanel
	UI_BUTTON = 2, # CUIButton
	UI_IMAGE = 3, # CUIImage
	UI_TEXTURE = 4, # CUITexture
	UI_LABEL = 5, # CUILabel
	UI_TEXTBOX = 6, # CUITextBox
	UI_EDIT = 7, # CUIEdit
	UI_CHECKBOX = 8, # CUICheckBox
	UI_RADIOBUTTON = 9, # CUIRadioButton
	UI_COMBOBOX = 10, # CUIComboBox
	UI_LISTBOX = 11, # CUIListBox
	UI_SCROLLBAR = 12, # CUIScrollBar
	UI_SLIDER = 13, # CUISlider
	UI_PROGRESSBAR = 14, # CUIProgressBar
	UI_TAB = 15, # CUITab
	UI_ITEMSLOT = 16, # CUIItemSlot
}
