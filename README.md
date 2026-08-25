<img width="196" height="292" alt="image" src="https://github.com/user-attachments/assets/c584aee0-f993-4455-9d80-e88994d0e140" />

AutoDismount by Fastshot will auto dismount you when you click Flight Masters and objects in game for project Emberveil.  A Private World of Warcraft server written with Unreal Engine 5 and overlaid with 1.12.1 addon support.

Also useful is this macro:

/run local f for i=0,31 do local b=GetPlayerBuff(i,"HELPFUL|CANCELABLE") if b and b>=0 then local t=GetPlayerBuffTexture(b) if t and t:find("Mount") then CancelPlayerBuff(b) f=1 break end end end if not f then UseContainerItem(0,12) end

