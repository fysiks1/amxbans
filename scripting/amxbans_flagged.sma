/* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
 * 
 * AMX Bans - http://www.amxbans.net
 *  Plugin - Flagged
 * 
 * Copyright (C) 2014  Ryan "YamiKaitou" LeBlanc
 * Copyright (C) 2009, 2010  Thomas Kurz
 * Copyright (C) 2003, 2004  Ronald Renes / Jeroen de Rover
 * 
 * 
 *  This program is free software; you can redistribute it and/or modify it
 *  under the terms of the GNU General Public License as published by the
 *  Free Software Foundation; either version 2 of the License, or (at
 *  your option) any later version.
 *
 *  This program is distributed in the hope that it will be useful, but
 *  WITHOUT ANY WARRANTY; without even the implied warranty of
 *  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU
 *  General Public License for more details.
 *
 *  You should have received a copy of the GNU General Public License
 *  along with this program; if not, write to the Free Software Foundation,
 *  Inc., 59 Temple Place, Suite 330, Boston, MA 02111-1307 USA
 *
 *  In addition, as a special exception, the author gives permission to
 *  link the code of this program with the Half-Life Game Engine ("HL
 *  Engine") and Modified Game Libraries ("MODs") developed by Valve,
 *  L.L.C ("Valve"). You must obey the GNU General Public License in all
 *  respects for all of the code used other than the HL Engine and MODs
 *  from Valve. If you modify this file, you may extend this exception
 *  to your version of the file, but you are not obligated to do so. If
 *  you do not wish to do so, delete this exception statement from your
 *  version.
 * 
 * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * */

#define PLUGINNAME "AMXBans Flagged"
#define PLUGINAUTHOR "YamiKaitou"
new const PLUGINVERSION[] = "6.13";

#include <amxmodx>
#include <amxmisc>
#include "include/amxbans_main.inc"
#include "include/amxbans_chat.inc"

new authid[33][35],ip[33][22],reason[33][100]//,Float:left[33]
new flagged_end[33]
new g_maxplayers

public plugin_init() {
	register_plugin(PLUGINNAME, PLUGINVERSION, PLUGINAUTHOR);
	g_maxplayers=get_maxplayers()
	AMXBansChatInit()
	register_dictionary("amxbans.txt")
}
public amxbans_player_flagged(id, sec_left, reas[])
{
	if (!is_user_connected(id))
		return PLUGIN_HANDLED;

	// Replace any pending announcement when a flag is refreshed.
	if (task_exists(id))
		remove_task(id);

	if (sec_left > 0)
		flagged_end[id] = get_systime() + sec_left;
	else
		flagged_end[id] = -1; // Permanent flag.

	get_user_authid(id, authid[id], charsmax(authid[]));
	get_user_ip(id, ip[id], charsmax(ip[]), 1);
	copy(reason[id], charsmax(reason[]), reas);

	set_task(10.0, "announce", id);
	return PLUGIN_HANDLED;
}

public amxbans_player_unflagged(id)
{
	if (task_exists(id))
		remove_task(id);

	flagged_end[id] = 0;
	authid[id][0] = '^0';
	ip[id][0] = '^0';
	reason[id][0] = '^0';
	return PLUGIN_HANDLED;
}

public announce(id)
{
	if (!is_user_connected(id))
		return PLUGIN_HANDLED;

	// Stop announcements when a timed flag has expired.
	if (flagged_end[id] > 0 && flagged_end[id] <= get_systime())
	{
		flagged_end[id] = 0;
		return PLUGIN_HANDLED;
	}

	new name[32];
	get_user_name(id, name, charsmax(name));

	// Only show messages to admins with ADMIN_CHAT.
	for (new i = 1; i <= g_maxplayers; i++)
	{
		if (!is_user_connected(i))
			continue;

		if (get_user_flags(i) & ADMIN_CHAT)
			AMXBansChat(i, "^3%L", LANG_PLAYER, "FLAGGED_PLAYER", name, authid[id], reason[id]);
	}

	// Repeat for both permanent and still-active timed flags.
	if (flagged_end[id] == -1 || flagged_end[id] > get_systime())
		set_task(60.0, "announce", id);

	return PLUGIN_HANDLED;
}

public client_disconnect(id)
{
	if (task_exists(id))
		remove_task(id);

	flagged_end[id] = 0;
	authid[id][0] = '^0';
	ip[id][0] = '^0';
	reason[id][0] = '^0';
}
