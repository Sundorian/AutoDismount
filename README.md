<img width="196" height="292" alt="image" src="https://github.com/user-attachments/assets/c584aee0-f993-4455-9d80-e88994d0e140" />

AutoDismount

**by Fastshot / Sundorian**

Drops mounts and shapeshifts automatically on Emberveil so you can talk to NPCs, open merchants, take flights, and gather without the “can’t do that while shapeshifted” block.

 Install

1. Put the `AutoDismount` folder in `Interface\AddOns`
2. `/reload`

 What it does

- Cancels Ghost Wolf, Bear, Cat, Aquatic, Travel, Moonkin, and Shadowform
- Dismounts
- Triggers when you target a friendly NPC, open a merchant or taxi window, or get a “mounted / wrong form” error
- Puts your NPC target back after the form drops

 Commands

`/ad` — help  
`/ad toggle` — on/off  
`/ad merchant` — merchant trigger  
`/ad taxi` — taxi trigger  
`/ad npc` — NPC target trigger  
`/ad forms` — shapeshift cancel  
`/ad debug` — debug messages  
`/ad test` — force a cancel  
`/ad scan` — show current buffs and remembered form

Also useful is this macro:

/run local f for i=0,31 do local b=GetPlayerBuff(i,"HELPFUL|CANCELABLE") if b and b>=0 then local t=GetPlayerBuffTexture(b) if t and t:find("Mount") then CancelPlayerBuff(b) f=1 break end end end if not f then UseContainerItem(0,12) end

For this macro I have my mount in slot #12 you will need to change this to whatever slot yours is in.  You can see at the end of the macro UseContainterItem(0,12)...change the 12 to your slot number.
