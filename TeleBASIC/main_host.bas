' DSRACER96 NODE (RYBINSK) BBS Shell

e$  = chr$(27)
r$  = e$ + "[31m"
y$  = e$ + "[93m"
c0$ = e$ + "[0m"
b$  = e$ + "[1m"
g$ = e$ + "[32m"

' Log visitor (thread-safe with POKE 123 mutex per BBS docs)
poke 123, 0
open "my_visitors.txt", as #1
10 if eof(1) then goto 20
input# 1, dump$
goto 10
20 print# 1, date$ + " " + time$ + " - User: " + user$ + " connected"
close #1
poke 123, 1

' Banner
print b$; g$; "=== WELCOME TO DSRACER96 NODE (RYBINSK) ==="; c0$
print "Type 'help' for available commands."

h$ = th_re$(th_hostname$, "[^\s]+")
acc$ = "GUEST"
if th_haslogin(h$) > 0 then acc$ = "LOGIN"
if th_hasroot(h$) > 0 then acc$ = "ROOT (#)"

' Main command loop
30 print acc$ + "$ ";
input ""; cmd$
if cmd$ = "help" then print "Commands: ufetch, spinner, netmap, guess-num, msg, exit" : goto 30
if cmd$ = "ufetch" then gosub 100 : goto 30
if cmd$ = "spinner" then gosub 200 : goto 30
if cmd$ = "netmap" then gosub 300 : goto 30
if cmd$ = "guess-num" then gosub 500 : goto 30
if cmd$ = "notes" then gosub 600 : goto 30
if cmd$ = "exit" then print "73! Disconnecting..." : end
if cmd$ <> "" then print cmd$; ": command not found"
goto 30

100 ' === UFETCH ===
    u$  = user$
    h$  = th_hostname$
    lv  = th_syslevel
    dt$ = date$
    tm$ = time$
    w   = width

    n$ = th_netstat$(h$)
    peers = th_re(n$, "[^\s]+", 1)

    print b$; g$; " * * * * * * * * * * * * * * * * * * * * * * * * * * * * * "
    print b$; g$; " *  ____  ____  ____                         ___   __    * "
    print b$; r$; " * |  _ \/ ___||  _ \ __ _  ___ ___ _ __    / _ \ / /_   * "
    print b$; r$; " * | | | \___ \| |_) / _` |/ __/ _ \ '__|  | (_) | '_ \  * "
    print b$; r$; " * | |_| |___) |  _ < (_| | (_|  __/ |      \__, | (_) | * "
    print b$; r$; " * |____/|____/|_| \_\__,_|\___\___|_|        /_/ \___/  * "
    print b$; g$; " *                                                       * "
    print b$; g$; " * * * * * * * * * * * * * * * * * * * * * * * * * * * * * "
    print c0$; " ---------------------------------------------------------"
    print "<*> "; b$; y$; u$; "@"; h$; c0$
    print "<*> "; r$; "NODE HOST              "; y$; " - "; c0$; h$
    print "<*> "; r$; "NODE LEVEL             "; y$; " - "; c0$; lv
    print "<*> "; r$; "NODE (ADMIN) | ACCESS  "; y$; " - "; c0$; acc$
    print "<*> "; r$; "NODE PEERS             "; y$; " - "; c0$; peers; " hosts"
    print c0$; " ---------------------------------------------------------"
    print "<*> "; y$; "DATE AND TIME          "; y$; " - "; c0$; dt$; " "; tm$
    print c0$; " ---------------------------------------------------------"
    print "<*> "; g$; "VISITOR                "; y$; " - "; c0$; u$
    print "<*> "; g$; "VISITOR TERM           "; y$; " - "; c0$; w; " cols | "; th_modem$
    print c0$; " ---------------------------------------------------------"
    return

200 ' === SPINNER ===
    sp$ = "|/-\"
    for i = 1 to 120
        ch$ = mid$(sp$, (i mod 4) + 1, 1)
        print chr$(13); ch$;
        sleep 0.15
    next i
    print ""
    return

300 ' === NETMAP TOPOLOGY SCANNER ===
    input "Start host (Enter for current): ", s$
    if s$ = "" then s$ = th_hostname$
    input "Max depth (e.g. 1 or 2): ", maxd

    erase visited, st_s$, st_n$, st_cnt, st_idx
    visited(s$) = 1
    d = 0
    print "Topology from "; s$; ":"
    gosub 400
    return

400 ' === DFS TRAVERSAL ===
    if d >= maxd then return
    n$ = th_netstat$(s$)
    if n$ = "" or left$(n$, 1) = "%" then return

    cnt = th_re(n$, "[^\s]+", 1)
    for idx = 1 to cnt
        h$ = th_re$(n$, "[^\s]+", idx)

        for i = 1 to d : print "  "; : next i
        st$ = ""
        if th_haslogin(h$) then st$ = " [LOGIN]"
        if th_hasroot(h$) then st$ = " [ROOT]"
        print "|-- "; h$; st$

        if visited(h$) = 1 then goto 410
        visited(h$) = 1

        ' Save recursion state onto stack
        st_s$(d) = s$ : st_n$(d) = n$ : st_cnt(d) = cnt : st_idx(d) = idx
        s$ = h$ : d = d + 1
        gosub 400
        d = d - 1 : s$ = st_s$(d) : n$ = st_n$(d) : cnt = st_cnt(d) : idx = st_idx(d)

410 next idx
    return

500 ' === Guess the number ===
    input "Random seed? ", seed
    randomize seed
    secret_num = int(rnd(1)*100) + 1
    print "Guess a number between 1 and 100"

    for done = 0 to 0 step 0
        input "Your guess? ", guess
        if guess = 0 then end
        if guess < secret_num then print "Too low"
        if guess > secret_num then print "Too high"
        if guess = secret_num then print "That's right!"
        if guess = secret_num then return
    next done
    return

600 ' === Notes ===
    print b$; g$; "[ DSRACER96 NODE :: MESSAGE BOARD ]"; c0$
    print "Share a note, tip, or say hello to fellow netrunners (max 120 chars)."
    print "---------------------------------------------------------"
    return
