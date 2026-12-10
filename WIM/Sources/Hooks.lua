--[[
This file contains hooks which are required by WIM's core.
Module specific hooks are found within it's own files.
]]


-------------------------------------------------------------------------------------------
-- The following hooks will account for anything that is being inserted into default chat frame and
-- spoofs other callers into thinking that they are actually linking into the chat frame.
--DEFAULT_CHAT_FRAME.editBox

local Hooked_ChatFrameEditBoxes = {};

-- may no longer be needed.... not sure of other addons depend on it...
local function hookChatFrameEditBox(editBox)
    if(editBox and not Hooked_ChatFrameEditBoxes[editBox:GetName()]) then
        hooksecurefunc(editBox, "Insert", function(self,theText)
				if(WIM.EditBoxInFocus) then
					WIM.EditBoxInFocus:Insert(theText);
				end
			end )

        -- can not hook GetText() because it taints the chat bar. Breaks /tar
        hooksecurefunc(editBox, "SetText", function(self,theText)
				local firstChar = "";
				--if a slash command is being set, ignore it. Let WoW take control of it.
				if(string.len(theText) > 0) then firstChar = string.sub(theText, 1, 1); end
				if(WIM.EditBoxInFocus and firstChar ~= "/") then
					WIM.EditBoxInFocus:SetText(theText);
				end
			end );
        hooksecurefunc(editBox, "HighlightText", function(self, theStart, theEnd)
				if(WIM.EditBoxInFocus) then
					WIM.EditBoxInFocus:HighlightText(theStart, theEnd);
				end
			end );
        Hooked_ChatFrameEditBoxes[editBox:GetName()] = true;
    end
end

hooksecurefunc("ChatEdit_ActivateChat", function(editBox)
        hookChatFrameEditBox(editBox);
    end);

   
function WIM.getVisibleChatFrameEditBox()
    for eb in pairs(Hooked_ChatFrameEditBoxes) do
        if _G[eb]:IsVisible() then
            return _G[eb];
        end
    end
end


-------------------------------------------------------------------------------------------

-- linking hooks
-- Replacing ChatEdit_GetActiveWindow or edit box methods taints Blizzard code that calls them and blocks protected actions.
hooksecurefunc("ChatEdit_InsertLink", function(text)
    if(text and WIM.EditBoxInFocus and not ChatEdit_GetActiveWindow()) then
        WIM.EditBoxInFocus:Insert(text);
    end
end);
if(ChatEdit_TryInsertChatLink) then
    hooksecurefunc("ChatEdit_TryInsertChatLink", function(link)
        if(link and WIM.EditBoxInFocus and not ChatEdit_GetActiveWindow() and IsModifiedClick("CHATLINK")) then
            WIM.EditBoxInFocus:Insert(link);
        end
    end);
end


--ItemRef Definitions
local registeredItemRef = {};
function WIM.RegisterItemRefHandler(cmd, fun)
    registeredItemRef[cmd] = fun;
end
hooksecurefunc("SetItemRef", function(link)
    if(string.sub(link, 1, 10) == "BNplayer::") then
        local data = string.sub(link, 11);
        for cmd, fun in pairs(registeredItemRef) do
            if(string.match(data, "^"..cmd..":")) then
                fun(data);
                return;
            end
        end
    end
end);




