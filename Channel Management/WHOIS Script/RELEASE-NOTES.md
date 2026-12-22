# FFX Whois v0.1.0-alpha

First public alpha of the lightweight FFX WHOIS utility.

- `!whois Nickname` in enabled channels.
- Original WHOIS colors and all thirteen historical numeric handlers.
- Private NOTICE results.
- Public humorous self-WHOIS and bot-WHOIS responses.
- One outstanding request, a cooldown and a timeout.
- No database or external dependencies.

Live DALnet testing verified normal and unknown nickname responses, private
NOTICE routing and both public jokes. All 74 mocked regression assertions
passed. Other numerics and IRCds remain pending live verification.

Enable explicitly with .chanset #channel +whois. If replacing the original
WHOIS script, restart Eggdrop after removing its source line. See README for
privacy, setup and protocol limitations.

Historical reference: Ford_Lawnmower's whois.tcl.
Independent implementation: FireFoX / FFX Projects.
