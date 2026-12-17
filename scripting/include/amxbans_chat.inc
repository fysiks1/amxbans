/* AMX Bans - chat helper
 * All AMXBans chat goes through CromChat, colors use ^1 normal, ^3 team, ^4 green, ^7 red. The prefix is set once per plugin
 * with AMXBansChatInit() in plugin_init, messages are sent with AMXBansChat().
 */

#if defined _amxbans_chat_included
	#endinput
#endif
#define _amxbans_chat_included

#include <amxmodx>
#include <cromchat>

#define AMXBANS_CHAT_PREFIX "^1[^4TargetCS^1] ^3»"

stock AMXBansChatInit()
{
	CC_SetPrefix(AMXBANS_CHAT_PREFIX)
}

stock AMXBansChat(const id, const fmt[], any:...)
{
	new msg[191]
	vformat(msg, charsmax(msg), fmt, 3)
	CC_SendMessage(id, "^1%s", msg)
	return 1
}
