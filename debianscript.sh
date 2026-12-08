#!/usr/bin/env bash
#==============================================================================
#
#  HOW TO RUN
#     sed -i 's/\r$//' cyberpatriot_debian12.sh   # only if copied from Windows/Google Docs
#     sudo bash cyberpatriot_debian12.sh
#     sudo bash cyberpatriot_debian12.sh <README-url-or-file>   # optional: point it at the README
#   No working sudo yet? Use a LOGIN root shell:   su -    then   bash /path/to/cyberpatriot_debian12.sh
#   (On Debian, plain `su` without the dash leaves /usr/sbin out of PATH.)
#
#  BEFORE YOU RUN IT
#   1. Answer the FORENSICS QUESTIONS first. This script removes users,
#      software and media files those questions often ask about.
#   2. Read the README. The script also reads it itself (from the Desktop
#      shortcut) and pre-fills the admins, standard users, groups and
#      critical services; you confirm each one. If it gets anything wrong,
#      answer "e" (edit) or "m" (type everything by hand) on its summary
#      screen — so still have ready: authorized admins, authorized standard
#      users, and every service the README calls "critical"/"required".
#   3. Open a SECOND terminal with a root shell (`sudo -i` or `su -`) and
#      leave it open until you've confirmed you can still log in and use sudo.
#
#  SAFETY DESIGN
#   * Nothing destructive happens without showing you what and asking first.
#   * Every config edit is backed up to /root/cp-backups and VALIDATED
#     (sshd -t, visudo -c, apache2ctl configtest, testparm, named-checkconf,
#     PAM module check, service restart check). Failed validation = rollback.
#   * Services the README needs are hardened, never removed.
#   * Packages are only purged if apt confirms it won't also remove the
#     desktop or a critical package. No `apt autoremove`; anything a purge
#     orphans is marked "manual" so a later autoremove can't strip the desktop.
#   * APT stays on Debian 12 repos only ("stable" is pinned to "bookworm",
#     because Debian 13 is now "stable").
#   * Your own account is never deleted, demoted or locked.
#   * Root is only locked if sudo is installed (Debian may not have it).
#   * Anything that looks like the CyberPatriot scoring engine is skipped.
#==============================================================================

if [ -z "${BASH_VERSION:-}" ]; then exec bash "$0" "$@"; fi
if [[ $EUID -ne 0 ]]; then echo "This script must be run as root:  sudo bash $0   (or from a 'su -' shell)"; exit 1; fi

# Debian's plain `su` keeps the calling user's PATH (no /usr/sbin), which breaks
# useradd, visudo, sysctl, ufw, ... so always use a full root PATH.
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
export DEBIAN_FRONTEND=noninteractive
export UCF_FORCE_CONFFOLD=1
export NEEDRESTART_SUSPEND=1
export APT_LISTCHANGES_FRONTEND=none
export APT_LISTBUGS_FRONTEND=none
# Lock::Timeout: wait (up to 10 min) instead of failing when automatic updates hold the apt lock
APT_OPTS=(-y -q -o DPkg::Lock::Timeout=600 -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold)
umask 022
SELF=$(readlink -f "$0" 2>/dev/null)
declare -A SAFE_PID=()
_p=$$; while [[ $_p =~ ^[0-9]+$ ]] && ((_p > 1)); do SAFE_PID[$_p]=1; _p=$(awk '/^PPid:/{print $2}' "/proc/$_p/status" 2>/dev/null); done

if [[ -t 1 ]]; then R=$'\e[1;31m'; G=$'\e[1;32m'; Y=$'\e[1;33m'; C=$'\e[1;36m'; W=$'\e[1m'; N=$'\e[0m'
else R=; G=; Y=; C=; W=; N=; fi
TTY=/dev/tty
if ! { : <"$TTY"; } 2>/dev/null; then echo "Run this script from a terminal window — it needs to ask you questions."; exit 1; fi

#----------------------------- main user / paths ------------------------------
MAIN_USER=${SUDO_USER:-}
if [[ -z $MAIN_USER || $MAIN_USER == root ]]; then
  guess=$(logname 2>/dev/null); [[ $guess == root ]] && guess=
  read -rp "Enter YOUR username (the account you log in with)${guess:+ [$guess]}: " MAIN_USER <"$TTY"
  MAIN_USER=${MAIN_USER:-$guess}
fi
if [[ -z $MAIN_USER ]] || ! id "$MAIN_USER" &>/dev/null; then echo "User '$MAIN_USER' does not exist."; exit 1; fi
if [[ $MAIN_USER == root ]]; then echo "Enter your normal (non-root) login account, not root."; exit 1; fi
MAIN_HOME=$(getent passwd "$MAIN_USER" | cut -d: -f6)
DESKTOP=$(runuser -u "$MAIN_USER" -- xdg-user-dir DESKTOP 2>/dev/null)
[[ -n $DESKTOP && $DESKTOP != "$MAIN_HOME" && -d $DESKTOP ]] || DESKTOP="$MAIN_HOME/Desktop"
[[ -d $DESKTOP ]] || { mkdir -p "$DESKTOP"; chown "$MAIN_USER": "$DESKTOP"; }   # don't leave a root-owned Desktop

STAMP=$(date +%Y%m%d-%H%M%S)
OUT="$DESKTOP/CP-Script"
LOGDIR="$OUT/logs"
LOG="$OUT/script.log"
REPORT="$OUT/REVIEW-ME.txt"
BACKUP="/root/cp-backups/$STAMP"
QUAR="/root/cp-quarantine"
mkdir -p "$LOGDIR" "$BACKUP/files" "$QUAR"
chmod 700 /root/cp-backups "$BACKUP" "$QUAR"
START=$(date +%s)
touch "$BACKUP/.start-marker"
{
  echo "CyberPatriot script review list (Debian 12) — $(date)"
  echo "Items marked [!] need YOUR attention. Everything else is info for forensics/manual checks."
  echo "Backups: $BACKUP     Quarantined files: $QUAR"
  echo
} >"$REPORT"
trap 'chown -R "$MAIN_USER": "$OUT" 2>/dev/null; chmod -R go-rwx "$OUT" 2>/dev/null' EXIT

#--------------------------------- logging ------------------------------------
ts()      { local t=$(( $(date +%s) - START )); printf '%02d:%02d' $((t/60)) $((t%60)); }
log()     { echo "[$(ts)] $*" >>"$LOG"; echo "${G}[+]${N} $*"; }
info()    { echo "[$(ts)]     $*" >>"$LOG"; echo "    $*"; }
warn()    { echo "[$(ts)] WARNING: $*" >>"$LOG"; echo "${Y}[!] $*${N}"; echo "[!] $*" >>"$REPORT"; }
review()  { echo "$*" >>"$REPORT"; }
section() { echo; echo "${C}==== $* ====${N}"; printf '\n==== %s ====\n' "$*" >>"$LOG"; }
run()     { "$@" >>"$LOG" 2>&1; }

#------------------------------- prompting ------------------------------------
ask_yn() {
  local ans
  while true; do
    read -rp "${Y}[?]${N} $1 [y/n]: " ans <"$TTY" || { echo; return 1; }   # terminal gone = "no"
    case "${ans,,}" in y|yes) return 0 ;; n|no) return 1 ;; esac
    echo "    Please type y or n."
  done
}
ask() { local __v; read -rp "${Y}[?]${N} $1 " __v <"$TTY" || true; printf '%s' "$__v"; }

#-------------------------------- utilities -----------------------------------
in_list()        { local x=$1 e; shift; for e in "$@"; do [[ $e == "$x" ]] && return 0; done; return 1; }
group_members()  { getent group "$1" | cut -d: -f4 | tr ',' ' '; }
user_in_group()  { group_members "$2" | tr ' ' '\n' | grep -qxF -- "$1"; }
# First call wins, so $BACKUP/files always holds the PRE-script original of each file.
backup_file()    { local f; for f in "$@"; do [[ -e $f && ! -e $BACKUP/files$f ]] && cp -a --parents "$f" "$BACKUP/files/" 2>/dev/null; done; return 0; }
uid_of()         { id -u "$1" 2>/dev/null; }

# The human UID range is FIXED at 1000-60000 (the Ubuntu/Debian/Mint default). Reading it from
# login.defs would let an image raise UID_MIN to 1500 and pass a UID-1200 user off as a system account.
LD_UID_MIN=$(awk '/^[[:space:]]*UID_MIN[[:space:]]/{print $2; exit}' /etc/login.defs 2>/dev/null)
LD_UID_MAX=$(awk '/^[[:space:]]*UID_MAX[[:space:]]/{print $2; exit}' /etc/login.defs 2>/dev/null)
UID_MIN=1000; UID_MAX=60000
# human_users also lists HIGH_USERS: accounts above UID_MAX that can log in (filled in later)
human_users()    { { awk -F: -v min="$UID_MIN" -v max="$UID_MAX" '!/^[+-]/ && $3>=min && $3<=max {print $1}' /etc/passwd
                     local h; for h in "${HIGH_USERS[@]}"; do id "$h" &>/dev/null && printf '%s\n' "$h"; done; } | awk 'NF && !s[$0]++'; }
is_human()       { local u; u=$(uid_of "$1") || return 1; (( u >= UID_MIN && u <= UID_MAX )) || in_list "$1" "${HIGH_USERS[@]}"; }

# Anything that looks like the CyberPatriot scoring engine / VM tools / README is never touched.
CP_PROTECT_RE='cyberpatriot|ccs|css|scor(e|ing)|aeacus|phocus|forensic|readme|vbox|virtualbox|vmware|vmtools|open-vm|spice-vdagent|qemu-ga'
is_protected()   { grep -qEi -- "$CP_PROTECT_RE" <<<"$1"; }

# Reverse-shell / downloader patterns (cron, systemd, autostart, shell rc files, processes)
SUSP='/dev/tcp/|/dev/udp/|bash -i|sh -i|nc [^|]*-e|ncat [^|]*-e|mkfifo|base64[[:space:]]+-d|python[0-9.]*[[:space:]]+-c|perl[[:space:]]+-e|socat|/tmp/|/dev/shm/|curl[^|]*\||wget[^|]*\|'
# Stricter subset for files a PACKAGE installed (those may legitimately mention /tmp etc.)
REVSH='/dev/tcp/|/dev/udp/|bash -i|nc [^|]*-e|ncat [^|]*-e|mkfifo|base64[[:space:]]+-d[[:space:]]*\||curl[^|]*\|[[:space:]]*(ba)?sh|wget[^|]*\|[[:space:]]*(ba)?sh'
# What `sudo -l -U USER` prints when USER has full admin rights
SUDO_ALL_RE='\(ALL([[:space:]]*:[[:space:]]*ALL)?\)[[:space:]]+(NOPASSWD:[[:space:]]*)?ALL[[:space:]]*$'

#----------------------- package-ownership helpers ----------------------------
# In system folders, anything no package installed is suspect (planted tools, backdoor
# scripts, cron jobs). Debian 12 has merged /usr, so /bin/x and /usr/bin/x are one file.
PKGFILES="$BACKUP/pkg-owned-files.txt"
build_pkgfiles() {
  cat /var/lib/dpkg/info/*.list 2>/dev/null | awk '{ print }
    /^\/(bin|sbin|lib|lib32|lib64|libx32)\//     { print "/usr" $0 }
    /^\/usr\/(bin|sbin|lib|lib32|lib64|libx32)\// { print substr($0, 5) }' | sort -u >"$PKGFILES"
}
pkg_owned()     { [[ -s $PKGFILES ]] || build_pkgfiles; grep -qxF -- "$1" "$PKGFILES"; }
not_pkg_owned() { [[ -s $PKGFILES ]] || build_pkgfiles; grep -vxFf "$PKGFILES"; }

#------------------------------ quarantine helpers ----------------------------
# "Quarantine" = move (not delete) into /root/cp-quarantine/files/<original path>.
# The file is gone from where the scoring engine looks, but you can still restore it.
quarantine() {
  local f=$1 dest="$QUAR/files$1"
  [[ -e $f || -L $f ]] || return 1
  if is_protected "$f"; then info "Not touching $f (looks like the scoring engine / VM tools)"; return 1; fi
  [[ $(readlink -f -- "$f") == "$SELF" ]] && return 1
  mkdir -p "$(dirname "$dest")" && mv -f -- "$f" "$dest" 2>/dev/null
}
peek() { # show what's inside an archive / what a file is, to help you decide
  case "${1,,}" in
    *.zip|*.jar|*.whl) command -v unzip >/dev/null && unzip -l "$1" 2>/dev/null | sed -n '4,8p' ;;
    *.tar|*.tar.*|*.tgz|*.tbz|*.tbz2|*.txz) tar -tf "$1" 2>/dev/null | head -5 ;;
    *.deb) dpkg-deb -f "$1" Package Description 2>/dev/null | head -3 ;;
    *) command -v file >/dev/null && file -b "$1" 2>/dev/null | cut -c1-100 ;;
  esac | sed 's/^/        /'
}
# Kill processes whose PROGRAM or an ARGUMENT is exactly this file (a precise
# 'pkill -f FILE' that can't hit an unrelated process that merely mentions the name).
kill_running() {
  local target=$1 d pid a exe argv n=0
  for d in /proc/[0-9]*; do
    pid=${d#/proc/}; [[ $pid == "$$" || -n ${SAFE_PID[$pid]:-} ]] && continue
    exe=$(readlink "$d/exe" 2>/dev/null) || continue
    if [[ ${exe% (deleted)} == "$target" ]]; then kill -9 "$pid" 2>/dev/null && ((n++)); continue; fi
    argv=(); mapfile -d '' -t argv 2>/dev/null <"$d/cmdline" || continue
    for a in "${argv[@]:1}"; do
      [[ ${a##*/} == "${target##*/}" ]] || continue
      [[ $a == /* ]] || a=$(readlink -f -- "$d/cwd/$a" 2>/dev/null)
      [[ $a == "$target" ]] && { kill -9 "$pid" 2>/dev/null && ((n++)); break; }
    done
  done
  ((n)) && info "Stopped $n running process(es) using $target"
  return 0
}
# quarantine_files "description" FILE... — lists them, then asks: all / each / none
quarantine_files() {
  local desc=$1 ans f n=0 keep=(); shift
  for f in "$@"; do is_protected "$f" || keep+=("$f"); done   # never offer the scoring engine's files
  set -- "${keep[@]}"
  if (($# == 0)); then info "No $desc found."; return 0; fi
  echo "${W}Found $# $desc:${N}"
  printf '   %s\n' "${@:1:40}"; (($# > 40)) && echo "   ... and $(($# - 40)) more (full list in REVIEW-ME.txt)"
  review "--- $desc ---"; printf '   %s\n' "$@" >>"$REPORT"; review ""
  while true; do
    read -rp "${Y}[?]${N} Quarantine them? [a]ll / [e]ach (ask per file) / [n]one: " ans <"$TTY" || { ans=n; break; }
    ans=${ans,,}; [[ $ans == a || $ans == e || $ans == n ]] && break
  done
  if [[ $ans == n ]]; then info "Left in place — listed in REVIEW-ME.txt"; return 0; fi
  for f in "$@"; do
    [[ -e $f ]] || continue
    if [[ $ans == e ]]; then
      echo "   $f  ($(du -h -- "$f" 2>/dev/null | cut -f1))"; peek "$f"
      ask_yn "   Quarantine it?" || continue
    fi
    quarantine "$f" && ((n++))
  done
  log "Quarantined $n $desc (originals kept under $QUAR/files)"
}

# Levenshtein distance (for typo warnings on usernames)
lev() {
  awk -v a="$1" -v b="$2" 'BEGIN{la=length(a); lb=length(b)
    for(i=0;i<=la;i++) d[i,0]=i; for(j=0;j<=lb;j++) d[0,j]=j
    for(i=1;i<=la;i++) for(j=1;j<=lb;j++){ c=(substr(a,i,1)==substr(b,j,1))?0:1
      x=d[i-1,j]+1; y=d[i,j-1]+1; z=d[i-1,j-1]+c; m=(x<y)?x:y; d[i,j]=(m<z)?m:z }
    print d[la,lb]}'
}

#------------------- hidden-account / privilege-trick helpers ------------------
# The account files are variables so every check can be tested against copies.
PW_F=/etc/passwd; SH_F=/etc/shadow; GR_F=/etc/group; GS_F=/etc/gshadow; NSS_F=/etc/nsswitch.conf
EXTRAUSERS_D=/var/lib/extrausers
# The ONLY shells that mean "can't log in". Matched as exact paths, so a planted
# /tmp/nologin (or a bash copy named nologin somewhere else) doesn't count.
NOLOGIN_SHELLS=" /usr/sbin/nologin /sbin/nologin /bin/false /usr/bin/false /bin/true /usr/bin/true /bin/sync /usr/bin/sync /sbin/shutdown /usr/sbin/shutdown /sbin/halt /usr/sbin/halt "
# Groups that give admin/root-equivalent power if you're in them (or have their GID)
PRIV_GROUP_NAMES=(root sudo admin wheel adm shadow disk kmem lxd docker)
HIGH_USERS=()          # filled in by the users section (UID > UID_MAX that can log in)
AKF_PATTERNS=()        # sshd AuthorizedKeysFile patterns (filled by load_akf_patterns)

has_shell()  { [[ -z $1 ]] && return 0; [[ $NOLOGIN_SHELLS != *" $1 "* ]]; }   # empty shell field = /bin/sh
pw_usable()  { # HASH -> 0 if it lets someone log in with a password (or with NO password)
  local h=$1
  [[ -z $h ]] && return 0                       # empty = no password needed at all
  [[ $h == '!'* || $h == '*'* || $h == x ]] && return 1   # locked / disabled  (NB: [!*] would mean "not *")
  return 0
}
load_akf_patterns() {
  local line
  AKF_PATTERNS=()
  if command -v sshd >/dev/null 2>&1; then
    mkdir -p /run/sshd 2>/dev/null
    line=$(sshd -T 2>/dev/null | awk 'tolower($1)=="authorizedkeysfile"{ $1=""; print; exit }')
  fi
  if [[ -z $line && -f /etc/ssh/sshd_config ]]; then
    line=$(cat /etc/ssh/sshd_config /etc/ssh/sshd_config.d/*.conf 2>/dev/null \
      | awk 'tolower($1)=="match"{exit} tolower($1)=="authorizedkeysfile"{ $1=""; print; exit }')
  fi
  [[ -z ${line// /} || ${line// /} == none ]] && line=".ssh/authorized_keys .ssh/authorized_keys2"
  read -ra AKF_PATTERNS <<<"$line"
}
user_keyfiles() { # USER HOME UID -> every authorized_keys path sshd would read for that user
  local u=$1 h=$2 id=$3 p
  ((${#AKF_PATTERNS[@]})) || AKF_PATTERNS=(.ssh/authorized_keys .ssh/authorized_keys2)
  for p in "${AKF_PATTERNS[@]}" .ssh/authorized_keys .ssh/authorized_keys2; do
    p=${p//%%/$'\001'}; p=${p//%h/$h}; p=${p//%u/$u}; p=${p//%U/$id}; p=${p//$'\001'/%}
    [[ $p == /* ]] || p="$h/$p"
    printf '%s\n' "$p"
  done | awk '!s[$0]++'
}
has_keys() { # USER HOME UID -> 0 if any of its authorized_keys files has a key in it
  local f
  while IFS= read -r f; do
    [[ -f $f ]] && grep -qvE '^[[:space:]]*(#|$)' "$f" 2>/dev/null && return 0
  done < <(user_keyfiles "$@")
  return 1
}
# Every account as: name<TAB>uid<TAB>gid<TAB>home<TAB>shell<TAB>login-hash (from passwd if it's
# not "x" — a hash hidden in /etc/passwd — otherwise from shadow; "<none>" = no shadow line)
acct_table() {
  awk -F: -v OFS='\t' 'NR==FNR { sh[$1]=$2; has[$1]=1; next }
    /^[+-]/ || NF < 7 { next }
    { h = ($2 != "x") ? $2 : (has[$1] ? sh[$1] : "<none>"); print $1, $3, $4, $6, $7, h }' "$SH_F" "$PW_F"
}
# Accounts outside the normal human UID range that can actually log in.
#   prints: sys|high <TAB> name <TAB> uid <TAB> reasons
find_hidden_accounts() {
  local n uid gid home shell hash kind why
  while IFS=$'\t' read -r n uid gid home shell hash; do
    [[ $uid =~ ^[0-9]+$ ]] || continue
    ((uid == 0)) && continue                                   # UID 0 is handled separately
    if ((uid < UID_MIN)); then kind=sys
    elif ((uid > UID_MAX)); then kind=high
    else continue; fi
    why=""
    [[ $hash == "<none>" ]] && hash='*'
    pw_usable "$hash" && { [[ -z $hash ]] && why+="${why:+, }has NO password" || why+="${why:+, }has a password"; }
    has_keys "$n" "$home" "$uid" && why+="${why:+, }has SSH keys"
    [[ $(awk -F: -v u="$n" '$1==u{print $2; exit}' "$PW_F") != x ]] && why+="${why:+, }password hidden in /etc/passwd"
    if [[ $kind == sys ]]; then
      has_shell "$shell" && [[ -n $why ]] || continue           # system account: shell AND a way in
      why="login shell ${shell:-/bin/sh}, $why"
    else
      ((uid == 65534)) && continue                              # nobody: never deleted (shell fixed later)
      has_shell "$shell" && why="login shell ${shell:-/bin/sh}${why:+, $why}"
      [[ -n $why ]] || continue
    fi
    printf '%s\t%s\t%s\t%s\n' "$kind" "$n" "$uid" "$why"
  done < <(acct_table)
}
# Non-human accounts that still have an interactive shell (name<TAB>uid<TAB>shell)
find_system_shells() {
  awk -F: -v OFS='\t' -v min="$UID_MIN" -v max="$UID_MAX" -v ok="$NOLOGIN_SHELLS" '
    /^[+-]/ || NF < 7 { next }
    $3 == 0 { next }
    ($3 < min || $3 > max) && index(ok, " " $7 " ") == 0 { print $1, $3, ($7 == "" ? "(empty = /bin/sh)" : $7) }' "$PW_F"
}
find_dup_names() { awk -F: '/^[+-]/{next} {c[$1]++} END{for (n in c) if (c[n] > 1) print n}' "$1"; }
find_dup_uids() { # uid<TAB>name1,name2,...  (UID 0 left out — handled as root backdoors)
  awk -F: -v OFS='\t' '/^[+-]/ || NF < 7 {next} $3 != 0 { c[$3]++; n[$3] = n[$3] (n[$3] == "" ? "" : ",") $1 }
    END { for (u in c) if (c[u] > 1) print u, n[u] }' "$PW_F" | sort -n
}
find_dup_gids() { # gid<TAB>name1,name2,...
  awk -F: -v OFS='\t' '/^[+-]/ || NF < 3 {next} { c[$3]++; n[$3] = n[$3] (n[$3] == "" ? "" : ",") $1 }
    END { for (g in c) if (c[g] > 1) print g, n[g] }' "$GR_F" | sort -n
}
priv_gids() { local g; for g in "${PRIV_GROUP_NAMES[@]}"; do awk -F: -v g="$g" '$1==g{print $3}' "$GR_F"; done | sort -un; }
# Groups that share a privileged group's GID under another name  (name<TAB>gid<TAB>privileged-name)
find_priv_gid_clones() {
  local gid names n pn
  while IFS=$'\t' read -r gid names; do
    pn=""; for n in ${names//,/ }; do in_list "$n" "${PRIV_GROUP_NAMES[@]}" && { pn=$n; break; }; done
    [[ -z $pn ]] && continue
    for n in ${names//,/ }; do in_list "$n" "${PRIV_GROUP_NAMES[@]}" || printf '%s\t%s\t%s\n' "$n" "$gid" "$pn"; done
  done < <(find_dup_gids)
}
# Accounts (any UID except root) whose PRIMARY group is a privileged one  (name<TAB>gid)
find_priv_primary() {
  local pg; pg=" $(priv_gids | tr '\n' ' ') "
  awk -F: -v OFS='\t' -v pg="$pg" '/^[+-]/ || NF < 7 {next} $1 != "root" && index(pg, " " $4 " ") {print $1, $4}' "$PW_F"
}
# gshadow problems: name<TAB>what   (a group password lets anyone "newgrp" into the group;
# a gshadow admin can add members with gpasswd; gshadow members also count for newgrp)
find_gshadow_issues() {
  awk -F: -v OFS='\t' 'NR==FNR { gm[$1] = $4; next }
    /^[+-]/ { next }
    $2 != "" && $2 !~ /^[!*]/ && $2 != "x" { print $1, "has a group PASSWORD (anyone who knows it can join with newgrp)" }
    $3 != ""                               { print $1, "has group administrators (" $3 ") who can add members" }
    ($1 in gm) && $4 != gm[$1]             { print $1, "member list differs from /etc/group (" $4 " vs " gm[$1] ")" }' "$GR_F" "$GS_F"
}
# NSS tricks: users hidden outside /etc/passwd
find_nss_issues() {
  local db src
  for db in passwd group shadow gshadow; do
    src=$(awk -v d="$db" '$1 == d ":" { $1 = ""; print; exit }' "$NSS_F" 2>/dev/null)
    for s in $src; do
      case $s in files|systemd|compat|'[NOTFOUND=return]'|'[SUCCESS=merge]') ;;
        *) printf 'nsswitch\t%s\t%s\n' "$db" "$s" ;; esac
    done
  done
  grep -nHE '^[+-]' "$PW_F" "$GR_F" "$SH_F" "$GS_F" 2>/dev/null | sed 's/^/compat\t/'
  for db in passwd group shadow; do
    [[ -s $EXTRAUSERS_D/$db ]] && printf 'extrausers\t%s\t%s\n' "$db" "$(cut -d: -f1 "$EXTRAUSERS_D/$db" | tr '\n' ' ')"
  done
}
# Names NSS knows that aren't in the flat files (needs a live system; systemd's own
# synthesized root/nobody and dynamic service users are left out)
find_getent_extras() {
  local db=$1 f; [[ $db == passwd ]] && f=$PW_F || f=$GR_F
  comm -23 <(getent "$db" 2>/dev/null | cut -d: -f1 | sort -u) <(cut -d: -f1 "$f" | sort -u) \
    | grep -vxE 'root|nobody|nogroup|systemd-.*'
}
# Usernames with spaces, non-ASCII look-alike letters, etc. (printed shell-quoted so they're visible)
find_bad_names() {
  local n
  while IFS= read -r n; do
    [[ $n =~ ^[A-Za-z_][A-Za-z0-9._-]*\$?$ ]] || printf '%q\n' "$n"
  done < <(LC_ALL=C awk -F: '!/^[+-]/{print $1}' "$PW_F")
}
# "bob" vs "Bob" / "b0b" / "bob1": name that looks like one of the authorized names
lookalike_of() { # NAME AUTH... -> prints the authorized name it imitates
  local n=$1 a; shift
  for a in "$@"; do
    [[ $n == "$a" ]] && continue
    if [[ ${n,,} == "${a,,}" ]] || (( ${#a} >= 3 && $(lev "${n,,}" "${a,,}") <= 1 )); then printf '%s\n' "$a"; return 0; fi
  done
  return 1
}
# Rewrite helpers (keep owner/mode: write a temp file, then cat it over the original)
rewrite_file() { # FILE [awk options...] AWK-PROGRAM   (the program is always the LAST argument)
  local f=$1; shift
  local prog=${!#}; set -- "${@:1:$#-1}"
  awk "$@" "$prog" "$f" >"$f.cptmp" && cat "$f.cptmp" >"$f"; rm -f "$f.cptmp"
}
dedupe_names()   { rewrite_file "$1" -F: '!/^[+-]/ && seen[$1]++ { next } { print }'; }   # keep the FIRST line per name
drop_compat()    { rewrite_file "$1" '!/^[+-]/'; }
gshadow_sanitize() { # no group passwords, no group admins
  rewrite_file "$GS_F" 'BEGIN{FS=OFS=":"} /^[+-]/{print; next} { if ($2 != "" && $2 !~ /^[!*]/) $2 = "!"; $3 = ""; print }'
}
nss_reset() { # put passwd/group/shadow/gshadow back to local files only (+systemd if it was there)
  local sys=""; grep -qE '^(passwd|group):.*systemd' "$NSS_F" && sys=" systemd"
  rewrite_file "$NSS_F" -v sys="$sys" '
    $1 == "passwd:" || $1 == "group:" { print $1 "         files" sys; next }
    $1 == "shadow:" || $1 == "gshadow:" { print $1 "         files"; next } { print }'
}
# sudoers: /etc/sudoers plus everything it @includes / @includedir's, recursively.
# (sudo skips files in an includedir whose name ends in ~ or contains a dot.)
declare -A SUDO_SEEN=()
sudoers_files() {
  local f=${1:-/etc/sudoers} kw arg g bn
  [[ -f $f && -z ${SUDO_SEEN[$f]:-} ]] || return 0
  SUDO_SEEN[$f]=1; printf '%s\n' "$f"
  while read -r kw arg; do
    arg=${arg%\"}; arg=${arg#\"}
    [[ $arg == /* ]] || arg="$(dirname "$f")/$arg"
    case $kw in
      @include|'#include') sudoers_files "${arg//%h/$(hostname -s 2>/dev/null)}" ;;
      @includedir|'#includedir')
        for g in "$arg"/*; do bn=${g##*/}; [[ -f $g && $bn != *~ && $bn != *.* ]] && sudoers_files "$g"; done ;;
    esac
  done < <(grep -E '^[[:space:]]*[@#]include(dir)?[[:space:]]' "$f" 2>/dev/null)
}
# Everyone sudo says can run something (name<TAB>first rule), asked of sudo itself — so
# aliases, groups, odd include files and GID tricks are all caught.
find_sudo_capable() {
  local n out
  command -v sudo >/dev/null 2>&1 || return 0
  while IFS= read -r n; do
    [[ $n == root ]] && continue
    out=$(sudo -n -l -U "$n" 2>/dev/null | awk '/may run the following commands/{f=1; next} f && NF {sub(/^[[:space:]]+/,""); print; exit}')
    [[ -n $out ]] && printf '%s\t%s\n' "$n" "$out"
  done < <(awk -F: '!/^[+-]/{print $1}' "$PW_F")
}
# PAM lines that let people in without a real password check  (file:line<TAB>why<TAB>text)
find_pam_backdoors() {
  local f
  for f in "${@:-/etc/pam.d/*}"; do
    [[ -f $f ]] || continue
    awk -v F="$f" -v OFS='\t' '
      { t = $0; sub(/^[[:space:]]+/, "", t) }
      t == "" || t ~ /^#/ || t ~ /^@include/ { next }
      { n = split(t, w, /[[:space:]]+/); type = w[1]; sub(/^-/, "", type)
        if (w[2] ~ /^\[/) { ctl = w[2]; i = 3; while (ctl !~ /\]$/ && i <= n) ctl = ctl " " w[i++]; mod = w[i] } else { ctl = w[2]; mod = w[3] }
        sub(/.*\//, "", mod)
        strong = (ctl == "sufficient" || ctl ~ /success=(done|ok)/ || ctl ~ /default=(done|ok)/)
        if (mod == "pam_permit.so" && type ~ /^(auth|account|password)$/ && ctl != "required" && ctl != "requisite" && ctl != "optional")
          print F ":" NR, "pam_permit.so with control \"" ctl "\" (succeeds with ANY password)", t
        else if (mod == "pam_succeed_if.so" && type == "auth" && strong)
          print F ":" NR, "pam_succeed_if.so as " ctl " (lets matching users in with no password)", t
        else if (mod == "pam_listfile.so" && type == "auth" && strong && t ~ /sense=allow/)
          print F ":" NR, "pam_listfile.so sense=allow as " ctl " (no password for listed users)", t
        else if (mod == "pam_rootok.so" && F !~ /\/(su|su-l|runuser|runuser-l|chfn|chsh|chpasswd|newusers|chage|passwd|polkit-1|sudo|sudo-i)$/ && strong)
          print F ":" NR, "pam_rootok.so as " ctl " outside su/chsh-type files", t
        else if (mod == "pam_exec.so" && type ~ /^(auth|account)$/)
          print F ":" NR, "pam_exec.so runs a program during login", t
      }' "$f"
  done
}
# PAM modules referenced in /etc/pam.d that no package installed (a planted/trojaned .so)
find_unowned_pam_modules() {
  local m p d found
  for m in $(grep -hvE '^[[:space:]]*#' /etc/pam.d/* 2>/dev/null | grep -oE '(/[^[:space:]]+)?pam_[A-Za-z0-9_]+\.so' | sort -u); do
    if [[ $m == /* ]]; then [[ -e $m ]] && { pkg_owned "$(readlink -f "$m")" || pkg_owned "$m" || printf '%s\n' "$m"; }; continue; fi
    found=""
    for d in /usr/lib/*/security /lib/*/security /usr/lib/security /lib/security /usr/lib64/security; do
      [[ -e $d/$m ]] || continue; found=1; p=$(readlink -f "$d/$m")
      pkg_owned "$p" || pkg_owned "$d/$m" || printf '%s\n' "$d/$m"
    done
  done | awk '!s[$0]++'
}
# Which package owns FILE (tries the merged-/usr twin too); prints the package name
pkg_of() {
  local f=$1 alt r
  for alt in "$f" "$(readlink -f "$f" 2>/dev/null)"; do
    [[ -z $alt ]] && continue
    for r in "$alt" "${alt#/usr}" "/usr$alt"; do
      dpkg-query -S -- "$r" 2>/dev/null | awk -F': ' 'NR==1{sub(/,.*/,"",$1); print $1; f=1} END{exit !f}' && return 0
    done
  done
  return 1
}
# Package file whose contents no longer match the package (dpkg --verify) -> 0 if MODIFIED
pkg_file_modified() {
  local f=$1 pkg r; pkg=$(pkg_of "$f") || return 1
  r=$(readlink -f "$f")
  dpkg --verify "$pkg" 2>/dev/null | awk '{print $NF}' | grep -qxF -e "$f" -e "$r" -e "${r#/usr}" -e "/usr${r#/usr}"
}
# Capabilities that amount to root  (file<TAB>caps)
DANGER_CAPS_RE='cap_setuid|cap_setgid|cap_dac_override|cap_dac_read_search|cap_sys_admin|cap_sys_ptrace|cap_sys_module|cap_chown|cap_fowner|cap_setfcap|cap_sys_rawio|cap_setpcap|^=ep|[[:space:]]=ep|all[=+]'
find_file_caps() {
  command -v getcap >/dev/null 2>&1 || return 0
  getcap -r "${@:-/usr /bin /sbin /lib /opt /home /root /tmp /var /srv /etc}" 2>/dev/null | awk '
    { if ($2 == "=") { f = $1; $1 = ""; $2 = ""; c = $0 } else { f = $1; $1 = ""; c = $0 }
      sub(/^[[:space:]]+/, "", c); print f "\t" c }' | awk '!s[$0]++'
}

# set_conf FILE KEY VALUE [SEP]  — replace first active "KEY..." line (drop duplicates) or append.
set_conf() {
  local f=$1 k=$2 v=$3 sep=${4- = }
  [[ -f $f ]] || { mkdir -p "$(dirname "$f")"; touch "$f"; }
  awk -v k="$k" -v v="$v" -v sep="$sep" '
    { t=$0; sub(/^[[:space:]]+/,"",t) }
    index(tolower(t),tolower(k))==1 { r=substr(t,length(k)+1)
      if (r=="" || r ~ /^[[:space:]=:]/) { if(!done){print k sep v; done=1}; next } }
    { print }
    END { if(!done) print k sep v }' "$f" >"$f.cptmp" && cat "$f.cptmp" >"$f"
  rm -f "$f.cptmp"
}

# ini_set FILE SECTION KEY VALUE [SEP]  — section-aware (gdm, lightdm, sddm, smb.conf, my.cnf)
ini_set() {
  local f=$1 s=$2 k=$3 v=$4 sep=${5-=}
  [[ -f $f ]] || { mkdir -p "$(dirname "$f")"; touch "$f"; }
  awk -v s="$s" -v k="$k" -v v="$v" -v sep="$sep" '
    function trim(x){ sub(/^[[:space:]]+/,"",x); sub(/[[:space:]]+$/,"",x); return x }
    function iskey(line,  t,r){ t=trim(line); if (index(tolower(t),tolower(k))!=1) return 0
      r=substr(t,length(k)+1); return (r=="" || r ~ /^[[:space:]]*=/) }
    { t=trim($0)
      if (t ~ /^\[.*\]$/) { if (insec && !done) { print k sep v; done=1 }
        insec=(tolower(t)==tolower("[" s "]")); print; next }
      if (insec && iskey($0)) { if (!done) { print k sep v; done=1 }; next }
      print }
    END { if (!done) { if (!insec) print "\n[" s "]"; print k sep v } }' "$f" >"$f.cptmp" && cat "$f.cptmp" >"$f"
  rm -f "$f.cptmp"
}

# sshd_set FILE KEY VALUE [replace_only] — case-insensitive; inserts before first Match block.
sshd_set() {
  local f=$1 k=$2 v=$3 ro=${4:-0}
  awk -v k="$k" -v v="$v" -v ro="$ro" '
    BEGIN{ lk=tolower(k) }
    { L[NR]=$0; t=$0; sub(/^[[:space:]]+/,"",t); split(t,a,/[[:space:]=]+/); w=tolower(a[1])
      if (w=="match" && !fm) fm=NR
      # only touch global-scope keys (before the first Match block); leave Match blocks alone
      if (w==lk && !fm) { L[NR]=k " " v; found=1 } }
    END{ for(i=1;i<=NR;i++){ if(!found && ro=="0" && fm==i) print k " " v; print L[i] }
         if(!found && ro=="0" && !fm) print k " " v }' "$f" >"$f.cptmp" && cat "$f.cptmp" >"$f"
  rm -f "$f.cptmp"
}

insert_before_first() { # FILE REGEX LINE
  awk -v re="$2" -v line="$3" '!done && $0 ~ re { print line; done=1 } { print }' "$1" >"$1.cptmp" && cat "$1.cptmp" >"$1"
  rm -f "$1.cptmp"
}

# comment_line FILE EXACT_LINE TAG — exact full-line match (lines may contain [ ] . * — not regex-safe)
comment_line() {
  awk -v t="$2" -v tag="$3" '$0==t{print "# " $0 "   # " tag; next} {print}' "$1" >"$1.cptmp" && cat "$1.cptmp" >"$1"
  rm -f "$1.cptmp"
}

# snapshot paths -> temp dir; restore_snapshot DIR puts them back (rollback)
snapshot()         { local d p; d=$(mktemp -d /root/cp-snap.XXXXXX); for p in "$@"; do [[ -e $p ]] && cp -a --parents "$p" "$d/"; done; echo "$d"; }
restore_snapshot() { [[ -d $1 ]] && cp -a "$1/." / ; }

#------------------------------ package helpers -------------------------------
is_installed()       { dpkg-query -W -f='${Status}' "$1" 2>/dev/null | grep -q "install ok installed"; }
installed_matching() { dpkg-query -W -f='${db:Status-Abbrev} ${Package}\n' "$@" 2>/dev/null | awk '$1 ~ /^ii/ {print $2}'; }
apt_busy() {
  if command -v fuser >/dev/null 2>&1; then
    fuser /var/lib/dpkg/lock-frontend /var/lib/dpkg/lock /var/lib/apt/lists/lock /var/cache/apt/archives/lock >/dev/null 2>&1
  else
    pgrep -x 'apt|apt-get|dpkg|aptitude|unattended-upgr|packagekitd' >/dev/null 2>&1
  fi
}
wait_for_apt() {
  local n=0
  while apt_busy; do
    ((n == 0)) && info "Another package manager (automatic updates / GNOME Software) is running — waiting..."
    sleep 5; ((n++))
    ((n >= 180)) && { warn "Package manager still busy after 15 minutes; continuing anyway."; break; }
  done
}
apt_install() {
  wait_for_apt
  apt-get install "${APT_OPTS[@]}" "$@" >>"$LOG" 2>&1
  local rc=$?; ((rc)) && warn "apt-get install $* failed (rc=$rc) — no internet / broken sources? See log."
  return $rc
}

# Packages that must never be removed as a side effect of purging something else (Debian names).
PROTECT_BASE='task-desktop|task-.*-desktop|gnome-core|gnome-shell|gnome-session|gnome-session-bin|gnome-session-common|gnome-settings-daemon|mutter|nautilus|gnome-control-center|gnome-terminal|gdm3|lightdm|lightdm-gtk-greeter|slick-greeter|sddm|cinnamon|cinnamon-core|cinnamon-desktop-environment|mate-core|mate-desktop-environment.*|xfce4|xfce4-session|xfce4-panel|xfdesktop4|kde-plasma-desktop|plasma-desktop|plasma-workspace|lxde|lxde-core|lxqt|lxqt-core|desktop-base|xorg|xserver-xorg|xserver-xorg-core|xwayland|network-manager|network-manager-gnome|dbus|systemd|systemd-sysv|sudo|apt|dpkg|adduser|libpam-runtime|libpam-modules|login|passwd|ufw|firefox-esr|policykit-1|polkitd|pkexec|unattended-upgrades|linux-image-amd64|linux-image-[0-9].*|grub-pc|grub-efi-amd64|grub-efi-amd64-signed|shim-signed|openssh-client|open-vm-tools.*|virtualbox-guest-.*|spice-vdagent|qemu-guest-agent'
PROTECT_PKG_RE="^(${PROTECT_BASE})$"   # extended after the service questions
REMOVED_PKGS=()

safe_purge() {
  local p=$1 sim q bad=() others
  is_installed "$p" || return 0
  if [[ $p =~ $PROTECT_PKG_RE ]]; then info "Keeping $p (needed by a required service / protected)"; return 0; fi
  wait_for_apt
  sim=$(apt-get -s purge "$p" 2>/dev/null | awk '/^(Purg|Remv) /{print $2}' | sed 's/:.*//')
  for q in $sim; do
    [[ $q == "$p" ]] && continue
    [[ $q =~ $PROTECT_PKG_RE ]] && bad+=("$q")
  done
  if ((${#bad[@]})); then
    warn "Did NOT remove '$p': apt would also remove ${bad[*]}. If the README says '$p' is prohibited, run 'sudo apt purge $p' yourself — but NEVER run 'apt autoremove' afterwards."
    return 1
  fi
  if apt-get purge "${APT_OPTS[@]}" "$p" >>"$LOG" 2>&1; then
    log "Removed package: $p"; REMOVED_PKGS+=("$p")
    others=$(printf '%s\n' $sim | grep -vxF -- "$p" | tr '\n' ' ')
    [[ -n $others ]] && { info "(apt also removed: $others)"; review "Note: removing $p also removed: $others"; }
  else
    warn "Failed to remove $p (see log)"
  fi
}

# A purge can turn a desktop metapackage's dependencies into "auto-removable".
# Mark anything apt would autoremove as manual, so a later `apt autoremove` is harmless.
pin_orphans() {
  local o; mapfile -t o < <(apt-get -s autoremove 2>/dev/null | awk '/^Remv /{print $2}')
  ((${#o[@]})) || return 0
  apt-mark manual "${o[@]}" >>"$LOG" 2>&1 \
    && info "Marked ${#o[@]} orphaned package(s) as manual so 'apt autoremove' can't remove them (list in log)"
  printf '   orphan kept: %s\n' "${o[@]}" >>"$LOG"
}

#------------------------------ service helpers -------------------------------
unit_name()   { [[ $1 == *.* ]] && echo "$1" || echo "$1.service"; }
unit_exists() { systemctl list-unit-files --no-legend "$(unit_name "$1")" 2>/dev/null | grep -q .; }
svc_disable() {
  local s u
  for s in "$@"; do
    u=$(unit_name "$s"); unit_exists "$u" || continue
    systemctl disable --now "$u" >>"$LOG" 2>&1 && log "Stopped & disabled $u"
  done
}
svc_restart_ok() { systemctl restart "$1" >>"$LOG" 2>&1; sleep 2; systemctl is-active --quiet "$1"; }

#-------------------------------- PAM helpers ---------------------------------
pam_module_exists() { local d; for d in /usr/lib/*/security /lib/*/security /usr/lib/security /lib/security /usr/lib64/security; do [[ -e $d/$1 ]] && return 0; done; return 1; }
pam_sanity_ok() {
  local f m; local rc=0
  for f in /etc/pam.d/common-auth /etc/pam.d/common-account /etc/pam.d/common-password /etc/pam.d/common-session; do
    [[ -f $f ]] || continue
    for m in $(grep -vE '^[[:space:]]*#' "$f" | grep -oE 'pam_[A-Za-z0-9_]+\.so' | sort -u); do
      pam_module_exists "$m" || { warn "PAM module $m used in $f does not exist!"; rc=1; }
    done
  done
  grep -qE '^[[:space:]]*auth[[:space:]].*pam_unix\.so' /etc/pam.d/common-auth || rc=1
  grep -qE '^[[:space:]]*password[[:space:]].*pam_unix\.so' /etc/pam.d/common-password || rc=1
  return $rc
}

###############################################################################
#  PHASE 1 — QUESTIONS (asked up front so the rest runs mostly unattended)
###############################################################################
# Read /etc/os-release as data — never source it (it's a file an attacker could plant code in)
osr() { sed -n "s/^$1=//p" /etc/os-release 2>/dev/null | head -1 | tr -d "\"'"; }
ID=$(osr ID); ID_LIKE=$(osr ID_LIKE); VERSION_ID=$(osr VERSION_ID); VERSION_CODENAME=$(osr VERSION_CODENAME); PRETTY_NAME=$(osr PRETTY_NAME)
OS_NAME=${PRETTY_NAME:-unknown}
CODENAME=${VERSION_CODENAME:-}
DEB_MAJOR=$(cut -d. -f1 /etc/debian_version 2>/dev/null)
[[ ${ID:-} == debian && ( ${VERSION_ID:-} == 12 || $DEB_MAJOR == 12 ) ]] && CODENAME=bookworm

clear
cat <<EOF
${C}=========================================================================
   CyberPatriot Debian 12 hardening script
=========================================================================${N}
 Detected OS : $OS_NAME  (codename: ${CODENAME:-?})
 Your account: $MAIN_USER
 sudo        : $(command -v sudo >/dev/null && echo installed || echo "NOT installed yet (the script installs it)")
 Logs/report : $OUT
 Backups     : $BACKUP
EOF
if [[ ${ID:-} != debian || $CODENAME != bookworm ]]; then
  echo "${R}This script is written for Debian 12 (bookworm).${N}"
  [[ ${ID:-} == ubuntu || ${ID:-} == linuxmint || ${ID_LIKE:-} == *ubuntu* ]] \
    && echo "${R}This is Ubuntu/Mint — use the Ubuntu/Mint version of the script instead.${N}"
  ask_yn "Continue anyway?" || exit 0
fi
echo
echo "${R}${W}STOP: answer the FORENSICS QUESTIONS before running this.${N}"
echo "${R}This script removes users, software and media files they may ask about.${N}"
ask_yn "Forensics questions answered (or answers saved) and README read?" || { echo "Run it again when you're ready."; exit 0; }

#---------------------------- README (automatic) ------------------------------
# Finds the README (Desktop shortcut -> URL or file), downloads it and pulls out
# the admins, standard users, "(you)", groups and critical services. They become
# the DEFAULT answers below (Enter accepts, typing overrides). Choose "m" on the
# summary screen to ignore it and answer everything by hand.
section "Reading the README"
README_OK=false; README_CRIT_FOUND=false; README_YOU=""
README_TXT="$LOGDIR/README.txt"
README_ADMINS=(); README_STD=(); README_GROUPS=()
declare -A README_SVC=()          # NEED_SSH -> critical | mentioned

# Service question variable = words that mean that service
README_SVC_RE=(
  "NEED_SSH=ssh|(^|[^v])sftp"
  "NEED_FTP=vsftpd|pure-?ftpd|proftpd|(^|[^s])ftp"
  "NEED_SAMBA=samba|(^|[^a-z])smb|cifs|windows file shar"
  "NEED_WEB=apache|httpd|nginx|lighttpd|web[ -]?(server|site|app)|wordpress|joomla|drupal|phpmyadmin"
  "NEED_MYSQL=mysql|mariadb"
  "NEED_PGSQL=postgres"
  "NEED_DNS=bind9|(^|[^a-z])(bind|dns)([^a-z]|$)"
  "NEED_MAIL=postfix|dovecot|exim|sendmail|mail[ -]?server|smtp|imap|pop3"
  "NEED_PRINT=cups|printing|printer"
  "NEED_NFS=(^|[^a-z])nfs"
  "NEED_TELNET=telnet"
  "NEED_VNC=vnc|xrdp|remote[ -]desktop|(^|[^a-z])rdp([^a-z]|$)"
)
README_SVC_ALL=$(IFS='|'; printf '%s' "${README_SVC_RE[*]#*=}")   # every service word, one regex

# README (HTML or pasted text) -> clean plain text, one item per line.
# perl-base is Essential on Ubuntu/Mint/Debian. -0777 reads the whole file, so tags and
# <script> blocks that span lines (or a whole page on one line) are handled.
readme_html2txt() {
  perl -0777 -pe '
    BEGIN { sub ent { my $c = shift; return chr($c) if $c < 128; return " " if $c == 160;
                      return "\"" if $c == 8220 || $c == 8221; return "\x27" if $c == 8216 || $c == 8217;
                      return "-" if $c == 8226 || $c == 8211 || $c == 8212; return ""; } }
    s/\r//g;
    s/\xef\xbb\xbf//g; s/\xe2\x80[\x8b-\x8f]//g;          # BOM, zero-width characters
    s/\xc2\xa0/ /g;                                       # non-breaking space (Firefox copy/paste)
    s/\xe2\x80[\x9c\x9d]/"/g; s/\xe2\x80[\x98\x99]/\x27/g; # curly quotes -> straight
    s/\xe2\x80[\xa2\x93\x94]/-/g;                         # bullet, en/em dash
    if (/<(html|body|head|p|pre|div|br|h[1-6]|ul|ol|li|table|b)\b[^>]*>/i) {   # only strip tags from HTML
      s/<!--.*?-->//gs;
      s/<(script|style|noscript|head)\b.*?<\/\1\s*>//gis;
      s/<li\b[^>]*>/\n- /gi;  s/<\/li\s*>//gi;
      s/<br\b[^>]*>/\n/gi;
      s/<\/?(p|div|tr|h[1-6]|pre|ul|ol|table|section|article|header|footer|blockquote|dl|dt|dd|center)\b[^>]*>/\n/gi;
      s/<\/t[dh]\s*>/ /gi;
      s/<[^>]*>//gs;
      s/&nbsp;/ /gi; s/&lt;/</gi; s/&gt;/>/gi; s/&quot;|&[lr]dquo;/"/gi; s/&apos;|&[lr]squo;/\x27/gi; s/&bull;/-/gi;
      s/&#(\d+);/ent($1)/ge; s/&#x([0-9a-f]+);/ent(hex($1))/gie;
      s/&amp;/&/gi;
    }
    s/[ \t]+$//mg; s/\n{3,}/\n\n/g;'
}
# One sentence per line (for groups, the to-do list, and prohibited-tool checks)
readme_sentences() { sed -E 's/([.!?])[[:space:]]+([A-Z"(])/\1\n\2/g' "$README_TXT"; }

# Where is it? A file on someone's Desktop with "readme" in the name.
readme_find() {
  local f
  for f in "$DESKTOP"/* /home/*/Desktop/* /root/Desktop/*; do
    [[ -f $f && ${f,,} == *readme* ]] && { printf '%s\n' "$f"; return 0; }
  done
  return 1
}
# A .desktop shortcut -> the URL / file it opens (only its Exec= / URL= lines); anything else -> itself
readme_target() {
  local f=$1 t lines
  if [[ ${f,,} == *.desktop ]]; then
    lines=$(grep -E '^(Exec|URL)(\[[^]]*\])?[[:space:]]*=' "$f")
    t=$(grep -m1 -oE '(https?|file)://[^"'"'"' ]+' <<<"$lines")
    [[ -z $t ]] && t=$(grep -oE '/[^"'"'"' ]+\.(html?|txt|md)' <<<"$lines" | head -1)
    printf '%s' "$t"
  else printf '%s' "$f"; fi
}
readme_fetch() { # URL or path -> raw README on stdout
  local s=$1
  case $s in
    http://*|https://*)
      if command -v wget >/dev/null; then wget -qO- -T 20 -t 2 -U 'Mozilla/5.0' -- "$s"
      elif command -v curl >/dev/null; then curl -fsSL --max-time 25 -A 'Mozilla/5.0' -- "$s"
      elif command -v python3 >/dev/null; then
        python3 -c 'import sys,urllib.request as u; r=u.Request(sys.argv[1],headers={"User-Agent":"Mozilla/5.0"}); sys.stdout.write(u.urlopen(r,timeout=25).read().decode("utf-8","replace"))' "$s"
      else return 1; fi ;;
    file://*) s=${s#file://}; s=${s#localhost}; s=$(printf '%b' "${s//%/\\x}"); cat -- "$s" ;;   # %20 -> space
    *) cat -- "$s" ;;
  esac
}
readme_editor() { # FILE — nano unless $EDITOR is set; talks to the real terminal
  local ed=${EDITOR:-}
  [[ -z $ed ]] && { command -v nano >/dev/null && ed="nano" || ed="vi"; }
  if [[ $TTY == /dev/tty ]]; then $ed "$1" </dev/tty >/dev/tty; else $ed "$1" <"$TTY"; fi
}
readme_paste() { # -> README_RAW
  echo "   In Firefox: open the README, press Ctrl+A then Ctrl+C."
  echo "   In the editor that opens: Ctrl+Shift+V to paste, then Ctrl+O, Enter, Ctrl+X to save and exit."
  local pf="$LOGDIR/README-pasted.txt"; : >"$pf"
  readme_editor "$pf"; README_RAW=$(cat "$pf")
}

# Prints "A name you" / "U name you" for every name in the two README lists.
readme_parse_users() {
  awk '
    function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
    function ok(n,  l) { l = tolower(n)
      return n ~ /^[A-Za-z_][A-Za-z0-9_.-]*$/ && length(n) <= 32 && l !~ /^(none|na|password|passwords|and|or|you)$/ }
    function emit(m, n, y) { print m, n, y; got = 1 }
    function inline(m, s,   a, k, i, cnt, nm, yy) {        # "bob (you), amy" after the colon
      k = split(s, a, /[ \t,;]+/); cnt = 0
      for (i = 1; i <= k; i++) {
        if (a[i] == "") continue
        if (tolower(a[i]) == "(you)") { if (cnt) yy[cnt] = 1; continue }
        if (ok(a[i])) { nm[++cnt] = a[i]; yy[cnt] = 0 }
      }
      for (i = 1; i <= cnt; i++) emit(m, nm[i], yy[i])
    }
    function header(m,   rest) {
      mode = m; got = 0; gap = 0; pend = ""
      rest = line; if (sub(/^[^:]*:/, "", rest) && trim(rest) != "") inline(m, trim(rest))
    }
    { line = trim($0); sub(/^[-*][ \t]*/, "", line); low = tolower(line) }
    # A header is the whole line ("Authorized Users:" / "Authorized Users: a, b"), never a sentence.
    low ~ /^authori[sz]ed[ \t]+administrators?([ \t]+and[ \t]+(standard[ \t]+)?users)?[ \t]*(\([^)]*\))?[ \t]*(:.*)?$/ { header("A"); next }
    low ~ /^authori[sz]ed[ \t]+(standard[ \t]+)?users?[ \t]*(\([^)]*\))?[ \t]*(:.*)?$/ { header("U"); next }
    mode == "" { next }
    line == "" { if (got) gap = 1; next }
    low ~ /^password[ \t]*:/ { if (pend != "") { emit(mode, pend, pendyou); pend = ""; gap = 0 }; next }
    {
      you  = (low ~ /\(you\)/) ? 1 : 0
      name = line; sub(/[ \t]*\(.*$/, "", name); name = trim(name)
      if (!ok(name)) { mode = ""; next }                  # a sentence = the list is over
      if (gap) {
        # After a blank line an admin only counts if a "password:" line follows it;
        # a standard-user list is over.
        if (mode == "A" && pend == "") { pend = name; pendyou = you; next }
        mode = ""; next
      }
      emit(mode, name, you)
    }'
}

# The critical-services list: a "Critical services:" heading and the items after it,
# or a sentence like "Apache2 is a critical service". Scoring rules ("points are
# deducted if critical services are stopped") are skipped.
readme_crit_region() {
  awk -v svc="$README_SVC_ALL" '
    { low = tolower($0) }
    low ~ /critical/ && low ~ /service/ && low !~ /(point|deduct|penal|scor)/ {
      print; n = 0; gap = 0
      on = (low ~ /:[ \t]*$/) || (length(low) < 40 && low !~ svc)   # a heading: the list follows
      next }
    on {
      if ($0 ~ /^[ \t]*$/) { gap = 1; next }
      item = ($0 ~ /^[ \t]*[-*]/) || (low ~ svc && length(low) < 50 && low !~ /\.[ \t]*$/)   # bullet, or a short non-sentence naming a service
      if (gap && !item) { on = 0; next }                 # blank line, then not a list item = done
      if (++n > 15) { on = 0; next }
      gap = 0; print }'
}

readme_extract() {
  local kind name you l g m members crit kv var re
  local -a seen=()
  README_ADMINS=(); README_STD=(); README_GROUPS=(); README_YOU=""; README_SVC=(); README_CRIT_FOUND=false

  while read -r kind name you; do
    # Linux usernames are lowercase; "Bob" in the README means the account "bob"
    [[ $name =~ [A-Z] ]] && ! id "$name" &>/dev/null && name=${name,,}
    case $kind in
      A) in_list "$name" "${README_ADMINS[@]}" || README_ADMINS+=("$name") ;;
      U) in_list "$name" "${README_ADMINS[@]}" "${README_STD[@]}" || README_STD+=("$name") ;;
    esac
    [[ $you == 1 ]] && README_YOU=$name
  done < <(readme_parse_users <"$README_TXT")

  # Groups, one sentence at a time:  'group named X'  'the group "X"'  'the "X" group'
  while IFS= read -r l; do
    l=${l//\'/\"}
    g=$(sed -nE 's/.*group[[:space:]]+(named|called)[[:space:]]+"?([A-Za-z_][A-Za-z0-9_-]*)"?.*/\2/Ip' <<<"$l" | head -1)
    [[ -z $g ]] && g=$(sed -nE 's/.*group[[:space:]]+"([A-Za-z_][A-Za-z0-9_-]*)".*/\1/Ip' <<<"$l" | head -1)
    [[ -z $g ]] && g=$(sed -nE 's/.*(^|[[:space:]])"?([A-Za-z_][A-Za-z0-9_-]*)"?[[:space:]]+group([^a-z]|$).*/\2/Ip' <<<"$l" | head -1)
    g=${g,,}
    [[ -z $g || $g =~ ^(a|an|the|new|this|that|same|each|any|user|users|their|his|her|its|primary|following|existing|correct|proper|sudo|admin|adm|wheel|root|administrators?)$ ]] && continue
    in_list "$g" "${seen[@]}" && continue; seen+=("$g")
    members=""
    for m in "${README_ADMINS[@]}" "${README_STD[@]}"; do
      grep -qiwF -- "$m" <<<"$l" && members+="${members:+,}$m"
    done
    README_GROUPS+=("$g${members:+:$members}")
  done < <(readme_sentences | grep -iE 'group' | grep -iE '(^|[^a-z])(create|add|new|make|member)')

  # Services: "critical" if in the critical-services list, else "mentioned" if named anywhere
  crit=$(readme_crit_region <"$README_TXT")
  for kv in "${README_SVC_RE[@]}"; do
    var=${kv%%=*}; re=${kv#*=}
    if grep -qiE -- "$re" <<<"$crit"; then README_SVC[$var]=critical; README_CRIT_FOUND=true
    elif grep -qiE -- "$re" "$README_TXT"; then README_SVC[$var]=mentioned; fi
  done
  # "Critical services: none"
  grep -qiE 'critical[^:]*:[[:space:]]*none|^[[:space:]]*-?[[:space:]]*none[.]?[[:space:]]*$' <<<"$crit" && README_CRIT_FOUND=true
}

readme_show() {
  local k kv crit=() ment=()
  for kv in "${README_SVC_RE[@]}"; do k=${kv%%=*}
    case ${README_SVC[$k]:-} in critical) crit+=("${k#NEED_}") ;; mentioned) ment+=("${k#NEED_}") ;; esac
  done
  $README_CRIT_FOUND && ((${#crit[@]} == 0)) && crit=("NONE")
  echo "${W}----------------------- WHAT THE README SAYS -----------------------${N}"
  echo " You                 : ${README_YOU:-(not marked)}"
  echo " Administrators      : ${README_ADMINS[*]:-(none found)}"
  echo " Standard users      : ${README_STD[*]:-(none found)}"
  echo " Groups to create    : ${README_GROUPS[*]:-(none found)}"
  echo " Critical services   : ${crit[*]:-(no list found — you will answer each one)}"
  echo " Also mentioned      : ${ment[*]:-(nothing)}   <- not listed as critical; check these yourself"
  echo "${W}---------------------------------------------------------------------${N}"
}

# Editable version of the results (if the parser got something wrong)
readme_edit() {
  local f="$LOGDIR/README-parsed.txt" kind val kv k
  { echo "# Fix anything that's wrong, then save and exit (nano: Ctrl+O, Enter, Ctrl+X)."
    echo "# One per line:   admin NAME   |   user NAME   |   group NAME:user1,user2   |   service NAME"
    echo "# Service names:  SSH FTP SAMBA WEB MYSQL PGSQL DNS MAIL PRINT NFS TELNET VNC"
    echo "#                 (apache, mariadb, vsftpd... work too).  No critical services:  service NONE"
    for k in "${README_ADMINS[@]}"; do echo "admin $k"; done
    for k in "${README_STD[@]}"; do echo "user $k"; done
    for k in "${README_GROUPS[@]}"; do echo "group $k"; done
    for kv in "${README_SVC_RE[@]}"; do k=${kv%%=*}; [[ ${README_SVC[$k]:-} == critical ]] && echo "service ${k#NEED_}"; done
    $README_CRIT_FOUND && ! grep -q critical <<<"${README_SVC[*]}" && echo "service NONE"
  } >"$f"
  readme_editor "$f"
  README_ADMINS=(); README_STD=(); README_GROUPS=(); README_CRIT_FOUND=false
  for k in "${!README_SVC[@]}"; do [[ ${README_SVC[$k]} == critical ]] && README_SVC[$k]=mentioned; done
  while read -r kind val _; do
    [[ -z $val ]] && continue
    case ${kind,,} in
      admin)   in_list "$val" "${README_ADMINS[@]}" || README_ADMINS+=("$val") ;;
      user)    in_list "$val" "${README_ADMINS[@]}" "${README_STD[@]}" || README_STD+=("$val") ;;
      group)   README_GROUPS+=("$val") ;;
      service) README_CRIT_FOUND=true
               for kv in "${README_SVC_RE[@]}"; do k=${kv%%=*}
                 if [[ ${val^^} == "${k#NEED_}" ]] || grep -qiE -- "${kv#*=}" <<<"$val"; then README_SVC[$k]=critical; fi
               done ;;
    esac
  done < <(grep -vE '^[[:space:]]*(#|$)' "$f")
}

# ---- 1) get the README text ----
README_RAW=""; README_FETCHED=false
if [[ -s $README_TXT ]] && ask_yn "Use the README saved by an earlier run ($README_TXT)?"; then
  README_OK=true
else
  src=""
  [[ ${1:-} == http*://* || -f ${1:-} ]] && src=$1          # README given as the script's argument
  if [[ -z $src ]] && rf=$(readme_find); then
    src=$(readme_target "$rf"); info "Found README shortcut: $rf"
  fi
  if [[ -n $src ]]; then
    info "Reading README from: $src"
    README_RAW=$(readme_fetch "$src" 2>>"${LOG:-/dev/null}"); README_FETCHED=true
  fi
  while [[ -z $README_RAW ]]; do
    echo "${Y}Couldn't get the README automatically${src:+ from $src}.${N}"
    echo "   1 = type its URL or file path     2 = paste its text     3 = skip (type everything by hand)"
    c=$(ask "Choice [1/2/3]:")
    case $c in
      1) src=$(ask "README URL or path:"); README_RAW=$(readme_fetch "$src" 2>>"${LOG:-/dev/null}"); README_FETCHED=true ;;
      2) readme_paste; README_FETCHED=false ;;
      3) break ;;
    esac
  done
  if [[ -n $README_RAW ]]; then
    printf '%s\n' "$README_RAW" >"$LOGDIR/README.raw"
    readme_html2txt <<<"$README_RAW" >"$README_TXT"
    README_OK=true
  fi
fi

# ---- 2) pull the answers out and confirm them ----
if $README_OK; then
  readme_extract
  # Downloaded but no user list (an error page, or the page builds itself with JavaScript)?
  if ((${#README_ADMINS[@]} == 0)) && $README_FETCHED \
     && ask_yn "No 'Authorized Administrators' list in what was downloaded. Paste the README text from Firefox instead?"; then
    readme_paste
    if [[ -n $README_RAW ]]; then
      printf '%s\n' "$README_RAW" >"$LOGDIR/README.raw"; readme_html2txt <<<"$README_RAW" >"$README_TXT"; readme_extract
    fi
  fi
  log "README read (plain-text copy: $README_TXT)"
  ((${#README_ADMINS[@]})) || warn "No 'Authorized Administrators' list found in the README — you'll type the users in."
  while true; do
    readme_show
    echo "   y = yes, use it     e = fix it in an editor     m = ignore it, I'll type everything by hand"
    c=$(ask "Does this match the README? [y/e/m]:")
    case ${c,,} in
      y|yes) break ;;
      e|n|no) readme_edit ;;
      m) README_OK=false; info "README ignored — answer every question by hand, like before."; break ;;
      *) echo "    Please type y, e or m." ;;
    esac
  done
  $README_OK && [[ -n $README_YOU && $README_YOU != "$MAIN_USER" ]] && \
    warn "The README marks '$README_YOU' as you, but you're logged in as '$MAIN_USER'. Check you're on the right account!"
  $README_OK && { echo "--- README parse (confirmed by you) ---"
    echo "   admins: ${README_ADMINS[*]}   users: ${README_STD[*]}   groups: ${README_GROUPS[*]}"
    echo "--- README to-do lines (things it asks you to do or not do) — tick each one off ---"
    readme_sentences \
      | grep -iE '(^|[^a-z])(must|should|required?|requires|needs?|do not|don.t|not (be )?(allowed|permitted|authori[sz]ed)|prohibited|unauthori[sz]ed|install(ed)?|remove|create|disable|enable|change|update|only)([^a-z]|$)' \
      | grep -viE '^[[:space:]]*password[[:space:]]*:' | awk 'length > 15' | sed -E 's/^[[:space:]-]*/   [ ] /' | head -60
    echo; } >>"$REPORT"
else
  info "No README — answer the questions by hand as usual."
fi

#--------------------------------- users --------------------------------------
section "Authorized users (copy them from the README)"
# ---- tricks that hide accounts from the normal user list ----
if [[ ${LD_UID_MIN:-1000} != 1000 || ${LD_UID_MAX:-60000} != 60000 ]]; then
  warn "/etc/login.defs was changed: UID_MIN=${LD_UID_MIN:-?} UID_MAX=${LD_UID_MAX:-?} (normal: 1000 / 60000) — that hides users from tools. This script uses 1000-60000 anyway and resets it."
fi
load_akf_patterns
HIGH_USERS=()
mapfile -t HIDDEN_RAW < <(find_hidden_accounts)
for l in "${HIDDEN_RAW[@]}"; do IFS=$'\t' read -r kind n uid why <<<"$l"; [[ $kind == high ]] && HIGH_USERS+=("$n"); done
((${#HIGH_USERS[@]})) && warn "Account(s) with a UID above $UID_MAX that can log in (hidden from normal user lists): ${HIGH_USERS[*]} — treated like normal users below"
mapfile -t BADNAMES < <(find_bad_names)
((${#BADNAMES[@]})) && warn "Usernames with odd characters (spaces, look-alike non-English letters...): ${BADNAMES[*]}"
mapfile -t HUMAN_USERS < <(human_users)
echo "Human accounts currently on this machine (UID $UID_MIN-$UID_MAX):"
printf '   %s\n' "${HUMAN_USERS[@]}"
mapfile -t UID0_USERS < <(awk -F: '$3==0 && $1!="root"{print $1}' /etc/passwd)

while true; do
  # README lists on the first pass; typed lists (README = Enter default) after a "no"
  if ${README_OK:-false} && ((${#README_ADMINS[@]})) && [[ ${README_USED:-false} == false ]]; then
    README_USED=true
    AUTH_ADMINS=("${README_ADMINS[@]}"); TMP_STD=("${README_STD[@]}")
    info "Using the user lists from the README (answer 'n' at the plan to type them yourself)"
  else
    def_a=""; def_s=""
    ${README_OK:-false} && { def_a="${README_ADMINS[*]}"; def_s="${README_STD[*]}"; }
    line=$(ask "AUTHORIZED ADMINISTRATORS (space/comma separated, include yourself)${def_a:+ [Enter = $def_a]}:")
    [[ -z $line ]] && line=$def_a
    read -ra AUTH_ADMINS <<<"${line//,/ }"
    line=$(ask "AUTHORIZED STANDARD USERS (space/comma separated, ${def_s:+[Enter = $def_s, - = none]}${def_s:-Enter if none}):")
    [[ -z $line ]] && line=$def_s
    [[ $line == - ]] && line=""
    read -ra TMP_STD <<<"${line//,/ }"
  fi
  in_list "$MAIN_USER" "${AUTH_ADMINS[@]}" || AUTH_ADMINS+=("$MAIN_USER")

  # drop system accounts typed by mistake; anyone listed as admin is an admin
  CLEAN=(); for u in "${AUTH_ADMINS[@]}"; do
    if id "$u" &>/dev/null && ! is_human "$u" && ! in_list "$u" "${UID0_USERS[@]}"; then
      echo "${Y}   '$u' is a system account — ignoring it.${N}"; continue; fi
    in_list "$u" "${CLEAN[@]}" || CLEAN+=("$u"); done; AUTH_ADMINS=("${CLEAN[@]}")
  AUTH_STD=(); for u in "${TMP_STD[@]}"; do
    if id "$u" &>/dev/null && ! is_human "$u" && ! in_list "$u" "${UID0_USERS[@]}"; then
      echo "${Y}   '$u' is a system account — ignoring it.${N}"; continue; fi
    in_list "$u" "${AUTH_ADMINS[@]}" "${AUTH_STD[@]}" || AUTH_STD+=("$u"); done
  AUTH_ALL=("${AUTH_ADMINS[@]}" "${AUTH_STD[@]}")

  TO_DELETE=(); TO_CREATE=(); TO_DEMOTE=(); TO_PROMOTE=()
  for u in "${HUMAN_USERS[@]}"; do
    [[ $u == "$MAIN_USER" ]] && continue
    in_list "$u" "${AUTH_ALL[@]}" || TO_DELETE+=("$u")
  done
  for u in "${AUTH_ALL[@]}"; do id "$u" &>/dev/null || TO_CREATE+=("$u"); done
  for g in sudo admin wheel; do
    getent group "$g" >/dev/null || continue
    for m in $(group_members "$g"); do
      [[ $m == root ]] && continue
      in_list "$m" "${AUTH_ADMINS[@]}" "${TO_DELETE[@]}" "${TO_DEMOTE[@]}" || TO_DEMOTE+=("$m")
    done
  done
  for u in "${AUTH_ADMINS[@]}"; do
    id "$u" &>/dev/null && ! id -nG "$u" | tr ' ' '\n' | grep -qx sudo && TO_PROMOTE+=("$u")
  done
  for u in "${TO_CREATE[@]}"; do in_list "$u" "${AUTH_ADMINS[@]}" && TO_PROMOTE+=("$u"); done

  echo
  echo "${W}----------------------------- USER PLAN -----------------------------${N}"
  echo " Administrators       : ${AUTH_ADMINS[*]}"
  echo " Standard users       : ${AUTH_STD[*]:-(none)}"
  echo "${R} DELETE (not in README): ${TO_DELETE[*]:-(none)}${N}"
  echo " Remove admin rights  : ${TO_DEMOTE[*]:-(none)}"
  echo " Give admin rights    : ${TO_PROMOTE[*]:-(none)}"
  echo " CREATE (missing)     : ${TO_CREATE[*]:-(none)}"
  ((${#UID0_USERS[@]})) && echo "${R} UID 0 (hidden root!) : ${UID0_USERS[*]}  -> authorized ones get a normal UID, others are deleted${N}"
  for c in "${TO_CREATE[@]}"; do for d in "${TO_DELETE[@]}"; do
    (( $(lev "${c,,}" "${d,,}") <= 2 )) && echo "${R} !! You typed '$c' (doesn't exist) but '$d' exists and would be DELETED. Typo?${N}"
  done; done
  for d in "${TO_DELETE[@]}"; do
    a=$(lookalike_of "$d" "${AUTH_ALL[@]}") && echo "${R} !! '$d' looks like authorized user '$a' — probably an impostor account (it will be DELETED)${N}"
    in_list "$d" "${HIGH_USERS[@]}" && echo "${R} !! '$d' has UID $(uid_of "$d") (above $UID_MAX — hidden from normal user lists)${N}"
  done
  echo "${W}----------------------------------------------------------------------${N}"
  ask_yn "Is this plan EXACTLY right?" && break
  echo "OK, enter the lists again."
done

# Hidden system accounts: UID below 1000, but a login shell AND a way in (a password, NO
# password, an SSH key, or a password hash hidden in /etc/passwd instead of /etc/shadow)
# A built-in account (www-data, sshd, postgres...) is locked down instead of deleted: deleting it
# breaks the software that runs as it. Built-in = UID below 100, or created by a package script.
is_pkg_account() { # NAME UID
  (( $2 < 100 )) && return 0
  grep -qsE "(adduser|useradd)[^#]*[[:space:]\"']$1([[:space:]\"']|$)" /var/lib/dpkg/info/*.postinst && return 0
  grep -qsE "^u[[:space:]]+$1[[:space:]]" /usr/lib/sysusers.d/*.conf
}
HIDDEN_DELETE=(); HIDDEN_LOCK=()
for l in "${HIDDEN_RAW[@]}"; do
  IFS=$'\t' read -r kind u uid why <<<"$l"
  [[ $kind == sys ]] || continue
  in_list "$u" "${AUTH_ALL[@]}" && continue
  if is_pkg_account "$u" "$uid"; then
    ask_yn "Built-in system account '$u' (UID $uid): $why — someone opened it up. LOCK it down (nologin shell, password locked, SSH keys removed)?" && HIDDEN_LOCK+=("$u")
  elif ask_yn "System account '$u' (UID $uid): $why — likely a hidden user. Delete it?"; then HIDDEN_DELETE+=("$u")
  else ask_yn "   Lock '$u' down instead (nologin shell, password locked, SSH keys removed)?" && HIDDEN_LOCK+=("$u"); fi
done
# Two names, one UID = one account to the kernel (the impostor owns the real user's files/processes)
DUP_RENUMBER=()
while IFS=$'\t' read -r duid dnames; do
  IFS=, read -ra dn <<<"$dnames"; dauth=()
  for n in "${dn[@]}"; do in_list "$n" "${AUTH_ALL[@]}" && dauth+=("$n"); done
  warn "UID $duid is shared by: ${dn[*]} — the system treats them as ONE account"
  for n in "${dn[@]}"; do
    in_list "$n" "${AUTH_ALL[@]}" "${TO_DELETE[@]}" "${HIDDEN_DELETE[@]}" && continue
    ask_yn "   Delete '$n' (not in the README, shares UID $duid)?" && HIDDEN_DELETE+=("$n")
  done
  ((${#dauth[@]} > 1)) && DUP_RENUMBER+=("${dauth[@]:1}")     # the first keeps the UID; the rest get new ones
done < <(find_dup_uids)
((${#DUP_RENUMBER[@]})) && info "Authorized users that will get their own UID: ${DUP_RENUMBER[*]}"

if ${README_OK:-false} && ((${#README_GROUPS[@]})); then
  echo "   README asks for: ${README_GROUPS[*]}"
  line=$(ask "Groups to create, format group:user1,user2 [Enter = README list above, - = none]:")
  [[ -z $line ]] && line="${README_GROUPS[*]}"
  [[ $line == - ]] && line=""
else
  line=$(ask "Groups the README wants created? Format group:user1,user2 (space between groups), Enter for none:")
fi
read -ra GROUP_SPECS <<<"$line"

#-------------------------------- password ------------------------------------
DEFAULT_PW='Cyb3rP@triot!2026'
while true; do
  read -rsp "${Y}[?]${N} New password for all OTHER authorized users (Enter = ${DEFAULT_PW}): " PW <"$TTY" || PW=""; echo
  if [[ -z $PW ]]; then PW=$DEFAULT_PW; break; fi
  if (( ${#PW} < 12 )) || ! [[ $PW =~ [A-Z] && $PW =~ [a-z] && $PW =~ [0-9] && $PW =~ [^A-Za-z0-9] ]]; then
    echo "    Needs 12+ characters with upper, lower, digit and symbol."; continue; fi
  read -rsp "    Confirm: " PW2 <"$TTY" || PW2=""; echo
  [[ $PW == "$PW2" ]] && break
  echo "    Passwords didn't match."
done
CHANGE_MAIN_PW=false
ask_yn "Also change YOUR password ($MAIN_USER)? Only if the README calls it weak — you MUST remember it." && CHANGE_MAIN_PW=true

#-------------------------------- services ------------------------------------
section "Critical services (answer from the README)"
# README answer = Enter default ([Y/n] critical, [y/N] not listed, no default if only mentioned)
ask_yn_def() { # "question" [y|n]  — Enter picks the default; no default = plain ask_yn
  local ans d=${2:-}
  [[ -z $d ]] && { ask_yn "$1"; return; }
  while true; do
    if [[ $d == y ]]; then read -rp "${Y}[?]${N} $1 [Y/n]: " ans <"$TTY"
    else read -rp "${Y}[?]${N} $1 [y/N]: " ans <"$TTY"; fi
    case "${ans:-$d}" in [Yy]|[Yy][Ee][Ss]) return 0 ;; [Nn]|[Nn][Oo]) return 1 ;; esac
    echo "    Please type y or n."
  done
}
svc_q() { # VAR "question" pkg...
  local var=$1 q=$2 tag="" p hint="" def=""; shift 2
  (($#)) && tag="(not installed)"     # follow-up questions name no package, so show no tag
  for p in "$@"; do is_installed "$p" && { tag="${G}(installed)${N}"; break; }; done
  if ${README_OK:-false} && (($#)); then   # follow-up questions get no README default
    case ${README_SVC[$var]:-} in
      critical)  hint="${G}README: CRITICAL${N}"; def=y ;;
      mentioned) hint="${Y}README mentions it, not as critical — check${N}" ;;
      *)         $README_CRIT_FOUND && { hint="README: not listed"; def=n; } ;;
    esac
  fi
  if ask_yn_def "$q $tag${hint:+ <$hint>}" "$def"; then printf -v "$var" true; else printf -v "$var" false; fi
}
SAMBA_GUEST=false; DB_REMOTE=false
svc_q NEED_SSH    "SSH server (OpenSSH) required?" openssh-server
svc_q NEED_FTP    "FTP server (vsftpd / pure-ftpd / proftpd) required?" vsftpd pure-ftpd proftpd-basic proftpd-core
svc_q NEED_SAMBA  "Samba (Windows file sharing) required?" samba
$NEED_SAMBA && svc_q SAMBA_GUEST "   ...must a share allow GUEST/anonymous access? (usually NO)"
svc_q NEED_WEB    "Web server (Apache / Nginx) required?" apache2 nginx nginx-core lighttpd
svc_q NEED_MYSQL  "MariaDB / MySQL required?" mariadb-server default-mysql-server mysql-server
svc_q NEED_PGSQL  "PostgreSQL required?" postgresql
if $NEED_MYSQL || $NEED_PGSQL; then svc_q DB_REMOTE "   ...must OTHER computers connect to the database? (usually NO)"; fi
svc_q NEED_DNS    "DNS server (BIND9) required?" bind9
svc_q NEED_MAIL   "Mail server (Exim / Postfix / Dovecot) required? Debian installs Exim by default." exim4-daemon-light exim4-daemon-heavy postfix dovecot-core
svc_q NEED_PRINT  "Printing (CUPS) required?" cups
svc_q NEED_NFS    "NFS file sharing required?" nfs-kernel-server
svc_q NEED_TELNET "Telnet server required? (almost never)" telnetd inetutils-telnetd
svc_q NEED_VNC    "Remote desktop (VNC / xrdp) required?" x11vnc xrdp tigervnc-standalone-server tightvncserver
DISABLE_IPV6=false
ipv6def=""
if ${README_OK:-false}; then
  ipv6hit=$(readme_sentences | grep -m1 -iE 'ipv6')
  if [[ -n $ipv6hit ]]; then echo "   README: ${ipv6hit:0:160}"     # mentioned: you decide (no default)
  else ipv6def=n; fi                                                 # not mentioned: leave IPv6 on
fi
ask_yn_def "Does the README say to DISABLE IPv6? (normally NO)" "$ipv6def" && DISABLE_IPV6=true

# Other servers Debian images sometimes ship — only asked about if installed.
echo
echo "${W}Other servers / apps found on this machine:${N}"
EXTRA_SERVERS=(
  "squid|squid|Squid web proxy" "squid-openssl|squid|Squid web proxy" "tinyproxy|tinyproxy|Tinyproxy web proxy"
  "privoxy|privoxy|Privoxy web proxy" "dnsmasq|dnsmasq|dnsmasq DNS/DHCP server" "isc-dhcp-server|isc-dhcp-server|ISC DHCP server"
  "minidlna|minidlna|MiniDLNA media server" "icecast2|icecast2|Icecast streaming server" "mosquitto|mosquitto|Mosquitto MQTT broker"
  "redis-server|redis-server|Redis database server" "memcached|memcached|Memcached server" "mongodb-server|mongodb|MongoDB server"
  "inspircd|inspircd|InspIRCd IRC server" "ngircd|ngircd|ngIRCd IRC server" "ircd-hybrid|ircd-hybrid|Hybrid IRC server"
  "tomcat9|tomcat9|Tomcat 9 Java web server" "tomcat10|tomcat10|Tomcat 10 Java web server"
  "docker.io|docker|Docker container engine" "webmin|webmin|Webmin web admin panel" "usermin|usermin|Usermin web panel"
  "snmpd|snmpd|SNMP agent" "openvpn|openvpn|OpenVPN (service only)" "rsync|rsync|rsync daemon (service only)"
)
SERVER_KEEP=(); SERVER_REMOVE=(); FOUND_EXTRA=0
for e in "${EXTRA_SERVERS[@]}"; do
  IFS='|' read -r pkg unit desc <<<"$e"
  is_installed "$pkg" || continue
  # openvpn / rsync are normal desktop packages — only a running/enabled *service* matters
  if [[ $desc == *"(service only)"* ]] && ! systemctl is-enabled --quiet "$unit" 2>/dev/null \
     && ! systemctl is-active --quiet "$unit" 2>/dev/null; then continue; fi
  FOUND_EXTRA=1
  # README hint: mentioned -> you decide; not mentioned -> Enter = No (remove)
  case $pkg in isc-dhcp-server) kw='dhcp' ;; inspircd|ngircd|ircd-hybrid) kw='irc' ;; mosquitto) kw='mosquitto|mqtt' ;;
    tomcat*) kw='tomcat' ;; docker.io) kw='docker|container' ;; snmpd) kw='snmp' ;; squid*) kw='squid' ;; *) kw=${desc%% *}; kw=${kw,,} ;; esac
  hint=""; xdef=""
  if ${README_OK:-false}; then
    if grep -qiE "(^|[^a-z])($kw)" "$README_TXT" 2>/dev/null; then hint=" <README mentions it — check>"; else xdef=n; hint=" <README: not mentioned>"; fi
  fi
  if ask_yn_def "$desc ($pkg) is installed. Is it REQUIRED by the README?$hint" "$xdef"; then SERVER_KEEP+=("$e"); else SERVER_REMOVE+=("$e"); fi
done
# Apps installed outside apt ("check the Software Manager app")
FLATPAK_REMOVE=(); SNAP_REMOVE=()
if command -v flatpak >/dev/null 2>&1; then
  while IFS=$'\t' read -r app name; do
    [[ -z $app ]] && continue; FOUND_EXTRA=1
    ask_yn "Flatpak app '${name:-$app}' ($app) is installed. Remove it? (yes unless the README requires it)" && FLATPAK_REMOVE+=("$app")
  done < <(flatpak list --system --app --columns=application,name 2>/dev/null)
fi
if command -v snap >/dev/null 2>&1; then
  while read -r sname _; do
    case $sname in ''|Name|core|core[0-9]*|snapd|bare|gtk-common-themes|gnome-[0-9]*|firefox|chromium) continue ;; esac
    FOUND_EXTRA=1
    ask_yn "Snap '$sname' is installed. Remove it? (yes unless the README requires it)" && SNAP_REMOVE+=("$sname")
  done < <(snap list 2>/dev/null)
fi
((FOUND_EXTRA)) || echo "   (none)"

echo
echo "Install updates at the END of the script?"
echo "   f = FULL upgrade (best for points; 10-40 minutes)"
echo "   c = critical packages only (bash, sudo, openssl, ssh, kernel, firefox-esr, ...)"
echo "   s = skip"
while true; do
  read -rp "${Y}[?]${N} Choice [f/c/s]: " UPDATE_MODE <"$TTY" || UPDATE_MODE=s; UPDATE_MODE=${UPDATE_MODE,,}
  [[ $UPDATE_MODE =~ ^[fcs]$ ]] && break
done

# Protect packages belonging to required services from being purged as collateral
EXTRA=""
$NEED_SSH    && EXTRA+="|openssh-server|openssh-sftp-server|ssh"
$NEED_FTP    && EXTRA+="|vsftpd|pure-ftpd.*|proftpd.*"
$NEED_SAMBA  && EXTRA+="|samba|samba-common|samba-common-bin|samba-.*"
$NEED_WEB    && EXTRA+="|apache2.*|libapache2-.*|php.*|nginx.*|lighttpd"
$NEED_MYSQL  && EXTRA+="|mysql-.*|mariadb-.*|default-mysql-.*"
$NEED_PGSQL  && EXTRA+="|postgresql.*"
$NEED_DNS    && EXTRA+="|bind9.*"
$NEED_MAIL   && EXTRA+="|postfix.*|dovecot.*|exim4.*|sendmail.*|bsd-mailx"
$NEED_PRINT  && EXTRA+="|cups.*"
$NEED_NFS    && EXTRA+="|nfs-kernel-server|nfs-common|rpcbind"
$NEED_TELNET && EXTRA+="|telnetd|inetutils-telnetd|telnetd-ssl|telnet|inetutils-telnet|openbsd-inetd|xinetd"
$NEED_VNC    && EXTRA+="|x11vnc|tigervnc.*|tightvncserver|vnc4server|xrdp"
for e in "${SERVER_KEEP[@]}"; do EXTRA+="|${e%%|*}"; done
PROTECT_PKG_RE="^(${PROTECT_BASE}${EXTRA})$"

# README-critical services that must end up enabled AND running ("name|units to try")
CRIT_GROUPS=()
$NEED_SSH   && CRIT_GROUPS+=("SSH|ssh ssh.socket")
$NEED_FTP   && CRIT_GROUPS+=("FTP|vsftpd pure-ftpd proftpd")
$NEED_SAMBA && CRIT_GROUPS+=("Samba|smbd")
$NEED_WEB   && CRIT_GROUPS+=("Web server|apache2 nginx lighttpd")
$NEED_MYSQL && CRIT_GROUPS+=("MariaDB/MySQL|mariadb mysql")
$NEED_PGSQL && CRIT_GROUPS+=("PostgreSQL|postgresql")
$NEED_DNS   && CRIT_GROUPS+=("DNS (BIND)|named bind9")
$NEED_MAIL  && CRIT_GROUPS+=("Mail|postfix exim4")
$NEED_PRINT && CRIT_GROUPS+=("Printing (CUPS)|cups")
$NEED_NFS   && CRIT_GROUPS+=("NFS|nfs-server nfs-kernel-server")
for e in "${SERVER_KEEP[@]}"; do IFS='|' read -r pkg unit desc <<<"$e"; CRIT_GROUPS+=("$desc|$unit"); done

echo
echo "${W}Summary:${N} SSH=$NEED_SSH FTP=$NEED_FTP Samba=$NEED_SAMBA Web=$NEED_WEB MySQL=$NEED_MYSQL PostgreSQL=$NEED_PGSQL"
echo "         DNS=$NEED_DNS Mail=$NEED_MAIL Print=$NEED_PRINT NFS=$NEED_NFS Telnet=$NEED_TELNET VNC=$NEED_VNC IPv6-off=$DISABLE_IPV6 Updates=$UPDATE_MODE"
RMLIST="$(for e in "${SERVER_REMOVE[@]}"; do printf '%s ' "${e%%|*}"; done)${FLATPAK_REMOVE[*]} ${SNAP_REMOVE[*]}"
[[ -n ${RMLIST// /} ]] && echo "         Also removing: $RMLIST"
ask_yn "Start hardening now?" || exit 0
review "Answers: SSH=$NEED_SSH FTP=$NEED_FTP Samba=$NEED_SAMBA Web=$NEED_WEB MySQL=$NEED_MYSQL PgSQL=$NEED_PGSQL DNS=$NEED_DNS Mail=$NEED_MAIL Print=$NEED_PRINT NFS=$NEED_NFS"
review ""

###############################################################################
#  PHASE 2 — HARDENING
###############################################################################
section "Backups"
tar -czpf "$BACKUP/etc.tar.gz" /etc 2>>"$LOG" && log "Full backup of /etc -> $BACKUP/etc.tar.gz"
cp -a /etc/pam.d "$BACKUP/pam.d.orig"
[[ -f /etc/sudoers ]] && cp -a /etc/sudoers "$BACKUP/sudoers.orig"
[[ -d /etc/sudoers.d ]] && cp -a /etc/sudoers.d "$BACKUP/sudoers.d.orig"
[[ -d /var/spool/cron ]] && cp -a /var/spool/cron "$BACKUP/spool-cron"
info "Restore a file later with:  sudo tar -xzpf $BACKUP/etc.tar.gz -C / etc/path/to/file"

section "Clearing immutable flags (a trick used to block fixes)"
# An immutable (chattr +i) file silently ignores every edit, so the script would "fix" it and
# nothing would change. Check everything the script touches — folders too (an immutable
# /etc/sudoers.d blocks new files) and the SSH key files it empties.
if command -v lsattr >/dev/null; then
  IMMN=0
  while IFS= read -r line; do
    a=${line%% *}; f=${line#* }
    [[ $a == *[ia]* && -e $f ]] || continue
    is_protected "$f" && continue
    chattr -i -a -- "$f" 2>>"$LOG" && { warn "Removed immutable/append-only flag from $f"; ((IMMN++)); }
  done < <(find /etc /root /var/spool/cron /usr/local /usr/bin /usr/sbin /usr/lib/x86_64-linux-gnu/security /boot/grub \
             /home -maxdepth 4 -xdev \( -type f -o -type d \) -print0 2>/dev/null | xargs -0 -r lsattr -d 2>/dev/null)
  ((IMMN)) || info "No immutable/append-only files found."
fi

#--------------------------------- APT ----------------------------------------
section "APT sources & package manager"
wait_for_apt; run dpkg --configure -a

# Official Debian package hosts (deb.debian.org, security.debian.org, ftp.XX.debian.org, ...)
OFFHOST='(([a-z0-9-]+\.)*debian\.org)'
OFFICIAL="https?://${OFFHOST}(/.*)?"
DEB_MIRROR=http://deb.debian.org/debian
DEB_SECMIRROR=http://security.debian.org/debian-security
DEB_COMPS="main contrib non-free non-free-firmware"
# host of the first URI on a one-line "deb ..." entry (skips [opt=..] blocks)
line_host()  { awk '{for(i=1;i<=NF;i++) if($i ~ /:\/\//){u=$i; sub(/^[a-z]+:\/\//,"",u); sub(/\/.*/,"",u); sub(/:.*/,"",u); print tolower(u); exit}}' <<<"$1"; }
# suite (release) of a one-line entry
line_suite() { awk '{i=2; if ($i ~ /^\[/) { while (i<NF && $i !~ /\]$/) i++; i++ } print $(i+1)}' <<<"$1"; }
is_off_host() { [[ $1 =~ ^${OFFHOST}$ ]]; }
ok_suite()    { [[ -n $CODENAME && $1 =~ ^${CODENAME}(-updates|-security|-backports)?$ ]]; }
# Prints why an entry is a problem (empty = fine)
entry_problem() {
  local h s; h=$(line_host "$1"); [[ -z $h ]] && return 0
  if ! is_off_host "$h"; then echo "third-party host $h"; return 0; fi
  [[ -z $CODENAME ]] && return 0
  s=$(line_suite "$1")
  ok_suite "$s" || echo "Debian release '$s' is not $CODENAME (mixing releases breaks the system)"
}
# Rewrite stable/oldstable suites on official lines to the codename (prints the new file)
pin_release_aliases() {
  awk -v cn="$CODENAME" '
    function host(u){ sub(/^[a-z]+:\/\//,"",u); sub(/\/.*/,"",u); sub(/:.*/,"",u); return tolower(u) }
    { t=$0; sub(/^[[:space:]]+/,"",t)
      if (t ~ /^deb(-src)?[[:space:]]/) {
        n=split(t,a,/[[:space:]]+/); i=2
        if (a[i] ~ /^\[/) { while (i<n && a[i] !~ /\]$/) i++; i++ }
        u=a[i]; s=a[i+1]
        if (host(u) ~ /(^|\.)debian\.org$/ && s ~ /^(old)?stable(-[a-z-]+)?$/) {
          ns=s; sub(/^(old)?stable/, cn, ns)
          p=index($0, u) + length(u); rest=substr($0, p); q=index(rest, s)
          $0=substr($0, 1, p-1) substr(rest, 1, q-1) ns substr(rest, q+length(s))
        }
      }
      print }' "$1"
}

fix_apt_sources() {
  local A=${APTDIR:-/etc/apt}
  local SL="$A/sources.list" SLD="$A/sources.list.d" DS f ln why
  DS="$SLD/debian.sources"
  mkdir -p "$SLD"

  # 1) Insecure apt.conf options (accept unsigned/weak packages) -> disable
  for f in "$A/apt.conf" "$A"/apt.conf.d/*; do
    [[ -f $f ]] || continue
    if grep -qiE '^[^/#]*(AllowUnauthenticated|AllowInsecureRepositories|AllowDowngradeToInsecureRepositories|AllowWeakRepositories)[^;]*(true|yes|"1")' "$f"; then
      backup_file "$f"
      sed -i -E 's@^([^/#]*(AllowUnauthenticated|AllowInsecureRepositories|AllowDowngradeToInsecureRepositories|AllowWeakRepositories).*)$@// \1  // disabled by CP script@I' "$f"
      warn "Disabled insecure APT option (unsigned packages allowed) in $f"
    fi
  done

  # 2) 'trusted=yes' / allow-insecure in source entries -> skips signature checks
  for f in "$SL" "$SLD"/*.list "$SLD"/*.sources; do
    [[ -f $f ]] || continue
    if grep -qiE 'trusted=yes|^[[:space:]]*Trusted:[[:space:]]*yes|allow-insecure=yes|allow-weak=yes' "$f"; then
      backup_file "$f"
      sed -i -E 's/trusted=yes/trusted=no/Ig; s/^([[:space:]]*Trusted:[[:space:]]*)yes/\1no/I; s/allow-insecure=yes/allow-insecure=no/Ig; s/allow-weak=yes/allow-weak=no/Ig' "$f"
      warn "Removed signature-check bypass (trusted=yes) from $f"
    fi
  done

  # 3) 'cdrom:' sources (left by DVD installs) make 'apt update' fail -> comment out
  for f in "$SL" "$SLD"/*.list; do
    [[ -f $f ]] || continue
    if grep -qE '^[[:space:]]*deb([[:space:]]|-src[[:space:]]).*cdrom:' "$f"; then
      backup_file "$f"
      sed -i -E 's@^([[:space:]]*deb([[:space:]]|-src[[:space:]]).*cdrom:.*)@# \1   # cdrom disabled by CP script@' "$f"
      warn "Commented out a 'cdrom:' APT source in $f (it blocks apt update)"
    fi
  done

  if [[ -z $CODENAME ]]; then
    warn "Could not detect the Debian codename — NOT touching sources.list. Verify it by hand."
    return
  fi

  # 4) 'stable'/'oldstable' -> 'bookworm'. Debian 13 is now 'stable', so leaving the alias
  #    makes apt try a whole-release upgrade.
  for f in "$SL" "$SLD"/*.list; do
    [[ -f $f ]] || continue
    pin_release_aliases "$f" >"$f.cptmp"
    if ! cmp -s "$f" "$f.cptmp"; then
      backup_file "$f"; cat "$f.cptmp" >"$f"
      warn "Changed 'stable'/'oldstable' to '$CODENAME' in $f (otherwise apt would jump to Debian 13)"
    fi
    rm -f "$f.cptmp"
  done

  # 5) Make sure the OFFICIAL repos (main + -updates + -security) are present & enabled
  if [[ -f $DS ]]; then
    # deb822 format (/etc/apt/sources.list.d/debian.sources)
    local dsbad=0 s u h
    for s in $(grep -iE '^[[:space:]]*Suites:' "$DS" | sed -E 's/^[^:]*:[[:space:]]*//'); do ok_suite "$s" || dsbad=1; done
    for u in $(grep -iE '^[[:space:]]*URIs:' "$DS" | sed -E 's/^[^:]*:[[:space:]]*//'); do
      h=$(line_host "deb $u x y"); [[ -n $h ]] && ! is_off_host "$h" && dsbad=1; done
    if ((dsbad)) || ! grep -qiE "^[[:space:]]*Suites:.*[[:space:]]${CODENAME}-security([[:space:]]|$)" "$DS" \
       || ! grep -qiE "^[[:space:]]*Suites:.*[[:space:]]${CODENAME}-updates([[:space:]]|$)" "$DS" \
       || grep -qiE '^[[:space:]]*Enabled:[[:space:]]*no' "$DS"; then
      backup_file "$DS"
      cat >"$DS" <<EOF
Types: deb
URIs: ${DEB_MIRROR}
Suites: ${CODENAME} ${CODENAME}-updates
Components: ${DEB_COMPS}
Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg

Types: deb
URIs: ${DEB_SECMIRROR}
Suites: ${CODENAME}-security
Components: ${DEB_COMPS}
Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg
EOF
      log "Restored official Debian sources (incl. -updates and -security) in $DS"
    else info "Official deb822 sources already present in $DS"; fi
  else
    # classic one-line format (/etc/apt/sources.list) — Debian 12's default
    has_pocket() { # $1 = "" | -updates | -security
      grep -hsE "^[[:space:]]*deb[[:space:]]+(\[[^]]*\][[:space:]]+)?${OFFICIAL}[[:space:]]+${CODENAME}$1[[:space:]]" \
        "$SL" "$SLD"/*.list 2>/dev/null | grep -q .
    }
    touch "$SL"; backup_file "$SL"
    # Re-enable commented-out official lines (main / -updates / -security only)
    sed -i -E "s@^#[[:space:]]*(deb[[:space:]]+(\[[^]]*\][[:space:]]+)?${OFFICIAL}[[:space:]]+${CODENAME}(-updates|-security)?[[:space:]])@\1@" "$SL"
    has_pocket ""          || echo "deb ${DEB_MIRROR} ${CODENAME} ${DEB_COMPS}" >>"$SL"
    has_pocket "-updates"  || echo "deb ${DEB_MIRROR} ${CODENAME}-updates ${DEB_COMPS}" >>"$SL"
    has_pocket "-security" || echo "deb ${DEB_SECMIRROR} ${CODENAME}-security ${DEB_COMPS}" >>"$SL"
    log "Official ${CODENAME}, ${CODENAME}-updates and ${CODENAME}-security repositories enabled ($SL)"
  fi

  # 6) Flag (and optionally disable) THIRD-PARTY repos and other-release Debian repos
  local reported=0
  #    one-line .list files (PPAs / vendor repos are usually one file each)
  for f in "$SLD"/*.list; do
    [[ -f $f ]] || continue
    local probs=()
    while IFS= read -r ln; do
      why=$(entry_problem "$ln"); [[ -n $why ]] && probs+=("$why")
    done < <(grep -E '^[[:space:]]*deb([[:space:]]|-src[[:space:]])' "$f" | grep -vE 'cdrom:')
    if ((${#probs[@]})); then
      reported=1
      warn "Unofficial APT entry in $f -> ${probs[*]}"
      review "[!] APT repo file: $f  (${probs[*]})"
      if ask_yn "   Disable $f ? (do this unless the README requires this repo)"; then
        backup_file "$f"; mv "$f" "$f.disabled-by-cp"
        log "Disabled repo file $f (renamed .disabled-by-cp)"
      else review "    (kept $f — confirm it is required)"; fi
    fi
  done
  #    deb822 .sources files (debian.sources was validated above)
  for f in "$SLD"/*.sources; do
    [[ -f $f && $f != "$DS" ]] || continue
    grep -qiE '^[[:space:]]*Enabled:[[:space:]]*no' "$f" && continue
    local uris suites badw="" u h s
    uris=$(grep -iE '^[[:space:]]*URIs:' "$f" | sed -E 's/^[^:]*:[[:space:]]*//')
    suites=$(grep -iE '^[[:space:]]*Suites:' "$f" | sed -E 's/^[^:]*:[[:space:]]*//')
    for u in $uris; do h=$(line_host "deb $u x y"); [[ -z $h ]] && continue; is_off_host "$h" || badw+="third-party host $h; "; done
    if [[ -z $badw ]]; then for s in $suites; do ok_suite "$s" || badw+="Debian release '$s'; "; done; fi
    if [[ -n $badw ]]; then
      reported=1
      warn "Unofficial deb822 repo in $f -> $badw"
      review "[!] deb822 repo: $f  ($badw URIs: $uris)"
      if ask_yn "   Disable $f ?"; then backup_file "$f"; mv "$f" "$f.disabled-by-cp"; log "Disabled $f"; fi
    fi
  done
  #    lines inside the MAIN sources.list (comment just the offending line)
  if [[ -f $SL ]]; then
    while IFS= read -r ln; do
      why=$(entry_problem "$ln"); [[ -z $why ]] && continue
      reported=1
      warn "Problem APT line in $SL -> $why"
      review "[!] APT line in $SL ($why): $ln"
      if ask_yn "   Comment out this line in $SL ? ($why)"; then
        backup_file "$SL"; comment_line "$SL" "$ln" "disabled by CP script"
        log "Commented out APT line in $SL"
      fi
    done < <(grep -E '^[[:space:]]*deb([[:space:]]|-src[[:space:]])' "$SL" | grep -vE 'cdrom:')
  fi
  ((reported==0)) && info "No third-party / other-release APT repositories found."
}
fix_apt_sources

{ echo "--- ACTIVE APT repositories after cleanup (should be Debian $CODENAME only, unless README requires more) ---"
  grep -hsvE '^[[:space:]]*(#|$)' /etc/apt/sources.list /etc/apt/sources.list.d/*.list 2>/dev/null | sed 's/^/   /'
  grep -hsE '^[[:space:]]*(URIs|Suites|Enabled):' /etc/apt/sources.list.d/*.sources 2>/dev/null | sed 's/^/   /'
  echo "--- APT signing keys (an unknown key = an attacker-trusted repo) ---"
  ls -1 /etc/apt/trusted.gpg /etc/apt/trusted.gpg.d/ /etc/apt/keyrings/ 2>/dev/null | sed 's/^/   /'
  echo; } >>"$REPORT"
wait_for_apt
# Packages HELD back or pinned below the security updates (attackers hold openssh/sudo/openssl
# so "apt upgrade" silently skips the fix)
HELD=$(apt-mark showhold 2>/dev/null | tr '\n' ' ')
if [[ -n ${HELD// /} ]]; then
  warn "Packages are HELD back from updates (apt-mark hold): $HELD"
  ask_yn "   Release the holds so these get updated?" && apt-mark unhold $HELD >>"$LOG" 2>&1 && log "Released apt holds on: $HELD"
fi
for f in /etc/apt/preferences /etc/apt/preferences.d/*; do
  [[ -f $f ]] || continue
  pkg_owned "$f" && continue
  bad=$(awk -v RS= '/Pin-Priority:[[:space:]]*-/ || /Pin:[[:space:]]*version/ {gsub(/\n/, " | "); print "   " $0}' "$f")
  [[ -z $bad ]] && continue
  warn "APT pin in $f blocks or freezes package versions:"; printf '%s\n' "$bad"
  review "[!] APT pin in $f: $bad"
  ask_yn "   Quarantine $f? (yes unless the README asked for this pin)" && quarantine "$f" && log "Quarantined APT pin file $f"
done

if apt-get update -q >>"$LOG" 2>&1; then
  log "apt-get update OK"; APT_OK=true
else
  APT_OK=false
  warn "apt-get update reported errors — a repo may be unreachable/misconfigured. Offending lines:"
  apt-get update 2>&1 | grep -iE '^(E:|W:|Err:)' | sed 's/^/     /' | tee -a "$LOG" >>"$REPORT"
fi

# Debian installs without sudo when a root password is set at install time.
if ! command -v sudo >/dev/null 2>&1; then
  apt_install sudo && log "Installed sudo (it was missing)"
fi

#--------------------------------- USERS --------------------------------------
section "Users & groups"
REAL_PW_CHANGED=()
backup_file "$PW_F" "$SH_F" "$GR_F" "$GS_F" "$NSS_F" /etc/login.defs
# 1) a second line for the same name (the FIRST one wins; the second one hides a different UID/shell)
for f in "$PW_F" "$SH_F" "$GR_F" "$GS_F"; do
  mapfile -t dnn < <(find_dup_names "$f"); ((${#dnn[@]})) || continue
  warn "$f has more than one line for: ${dnn[*]}"
  for n in "${dnn[@]}"; do awk -F: -v n="$n" '$1==n{print "        line " NR ": " $0}' "$f"; done
  ask_yn "   Keep only the FIRST line for each of these names in $f?" && { dedupe_names "$f"; log "Removed duplicate entries for ${dnn[*]} from $f"; }
done
# 2) users that live OUTSIDE /etc/passwd: NIS compat (+/-) lines, extrausers, LDAP/SSSD/NIS sources
mapfile -t NSSI < <(find_nss_issues)
mapfile -t NSSX < <(find_getent_extras passwd; find_getent_extras group)
if ((${#NSSI[@]} + ${#NSSX[@]})); then
  warn "Account lookups can see users/groups that are NOT in /etc/passwd or /etc/group:"
  printf '        %s\n' "${NSSI[@]//$'\t'/  }" ${NSSX[@]:+"visible via getent only: ${NSSX[*]}"}
  { echo "--- Account sources outside /etc/passwd (nsswitch / compat / extrausers) ---"; printf '   %s\n' "${NSSI[@]//$'\t'/  }" "${NSSX[@]}"; echo; } >>"$REPORT"
  if ask_yn "   Use ONLY the local files for users/groups (removes +/- lines and extrausers)? (yes unless the README uses LDAP/SSSD/NIS)"; then
    nss_reset; for f in "$PW_F" "$GR_F" "$SH_F" "$GS_F"; do drop_compat "$f"; done
    for db in passwd group shadow gshadow; do [[ -s $EXTRAUSERS_D/$db ]] && quarantine "$EXTRAUSERS_D/$db"; done
    log "User/group lookups now come from /etc/passwd, /etc/group, /etc/shadow only"
  fi
fi
# 3) hashes hidden in /etc/passwd, shadow lines with no user, gshadow passwords/admins/members
hp=$(awk -F: '!/^[+-]/ && NF>=7 && $2 != "x" {printf "%s ", $1}' "$PW_F")
[[ -n $hp ]] && warn "Password hash(es) stored directly in /etc/passwd (bypasses /etc/shadow): $hp— moving them to /etc/shadow"
orph=$(awk -F: 'NR==FNR{p[$1]=1; next} !/^[+-]/ && !($1 in p){printf "%s ", $1}' "$PW_F" "$SH_F")
[[ -n $orph ]] && warn "/etc/shadow had entries for users that don't exist: $orph— removing them"
mapfile -t GSI < <(find_gshadow_issues)
if run pwconv && run grpconv; then info "pwconv/grpconv: passwd/shadow and group/gshadow re-synced"
else warn "pwconv/grpconv failed — check the account files by hand (pwck -r; grpck -r)"; fi
if ((${#GSI[@]})); then
  for l in "${GSI[@]}"; do warn "gshadow: group ${l%%$'\t'*} ${l#*$'\t'}"; done
  gshadow_sanitize && log "gshadow: removed group passwords and group administrators (members re-synced from /etc/group)"
fi
# 4) a tampered login.defs UID/GID range
if [[ ${LD_UID_MIN:-1000} != 1000 || ${LD_UID_MAX:-60000} != 60000 ]]; then
  for kv in "UID_MIN 1000" "UID_MAX 60000" "GID_MIN 1000" "GID_MAX 60000"; do set_conf /etc/login.defs "${kv% *}" "${kv#* }" $'\t'; done
  log "login.defs: UID/GID range reset to 1000-60000"
fi
for u in "${TO_CREATE[@]}"; do
  if useradd -m -s /bin/bash "$u" >>"$LOG" 2>&1; then log "Created user $u (listed in README)"; else warn "Could not create user $u"; fi
done
# Every authorized user needs a home folder (later, DEFAULT_HOME=no refuses logins without one)
for u in "${AUTH_ALL[@]}"; do
  id "$u" &>/dev/null && is_human "$u" || continue
  h=$(getent passwd "$u" | cut -d: -f6)
  [[ -n $h && $h != / && ! -d $h ]] || continue
  if command -v mkhomedir_helper >/dev/null; then mkhomedir_helper "$u" 0027 >>"$LOG" 2>&1
  else mkdir -p "$h" && cp -rT /etc/skel "$h" && chown -R "$u": "$h" && chmod 750 "$h"; fi
  [[ -d $h ]] && log "Created missing home folder $h for $u"
done

for u in "${TO_DELETE[@]}" "${HIDDEN_DELETE[@]}"; do
  [[ $u == "$MAIN_USER" || $u == root || -z $u ]] && continue
  uid=$(uid_of "$u") || continue
  # never pkill a UID another account also uses (that would kill the REAL user's session — maybe yours)
  (( uid >= UID_MIN )) && (( $(awk -F: -v i="$uid" '$3==i' /etc/passwd | wc -l) == 1 )) && pkill -KILL -u "$u" 2>/dev/null
  crontab -r -u "$u" 2>/dev/null
  if userdel -f "$u" >>"$LOG" 2>&1; then log "Deleted unauthorized user: $u (home folder kept for forensics)"
  else warn "Failed to delete user $u"; fi
done

# Built-in system accounts someone opened up: close them again (don't delete — software runs as them)
for u in "${HIDDEN_LOCK[@]}"; do
  id "$u" &>/dev/null || continue
  usermod -s /usr/sbin/nologin "$u" >>"$LOG" 2>&1
  passwd -l "$u" >>"$LOG" 2>&1
  h=$(getent passwd "$u" | cut -d: -f6); uidn=$(uid_of "$u")
  while IFS= read -r kf; do
    [[ -f $kf ]] && grep -qvE '^[[:space:]]*(#|$)' "$kf" || continue
    backup_file "$kf"; cp -a "$kf" "$QUAR/$(tr / _ <<<"$kf")" 2>/dev/null; : >"$kf"
  done < <(user_keyfiles "$u" "$h" "$uidn")
  log "Locked down system account $u: shell nologin, password locked, SSH keys removed (copies in $QUAR)"
done

# Users with UID 0 besides root are root backdoors
for u in "${UID0_USERS[@]}"; do
  if in_list "$u" "${AUTH_ALL[@]}"; then
    newuid=$(awk -F: -v min="$UID_MIN" -v max="$UID_MAX" 'BEGIN{m=min-1} $3>m && $3<=max {m=$3} END{print m+1}' /etc/passwd)
    cp -a /etc/passwd "$BACKUP/passwd.before-uid0-fix"
    awk -F: -v OFS=: -v u="$u" -v n="$newuid" '$1==u{$3=n} {print}' /etc/passwd >/etc/passwd.cptmp \
      && cat /etc/passwd.cptmp >/etc/passwd; rm -f /etc/passwd.cptmp
    h=$(getent passwd "$u" | cut -d: -f6)
    [[ $h == /home/* && -d $h ]] && chown -R "$newuid" "$h"
    log "User $u had UID 0 (root-equivalent) — changed to UID $newuid"
  else
    # NOTE: never pkill a UID-0 name (it would kill every root process)
    if userdel -f "$u" >>"$LOG" 2>&1; then log "Deleted UID-0 backdoor user $u"; else warn "Could not delete UID-0 user $u — remove its line from /etc/passwd manually"; fi
  fi
done

# Authorized users that shared a UID with another authorized user get their own UID
for u in "${DUP_RENUMBER[@]}"; do
  id "$u" &>/dev/null || continue
  olduid=$(uid_of "$u")
  newuid=$(awk -F: -v min="$UID_MIN" -v max="$UID_MAX" 'BEGIN{m=min-1} $3>m && $3<=max {m=$3} END{print m+1}' /etc/passwd)
  awk -F: -v OFS=: -v u="$u" -v n="$newuid" '$1==u{$3=n} {print}' /etc/passwd >/etc/passwd.cptmp && cat /etc/passwd.cptmp >/etc/passwd; rm -f /etc/passwd.cptmp
  h=$(getent passwd "$u" | cut -d: -f6)
  [[ $h == /home/* && -d $h ]] && find "$h" -xdev -uid "$olduid" -exec chown -h "$newuid" {} + 2>/dev/null
  log "User $u shared UID $olduid with another account — now has its own UID $newuid"
done

# Primary group tricks: a primary GID of root/sudo/adm/shadow/disk/... gives silent extra rights.
# Humans get their own group; system accounts get nogroup.
while IFS=$'\t' read -r u g; do
  if is_human "$u"; then
    getent group "$u" >/dev/null || groupadd "$u"
    usermod -g "$u" "$u" >>"$LOG" 2>&1 && log "Changed primary group of $u from privileged GID $g to its own group"
  else
    usermod -g nogroup "$u" >>"$LOG" 2>&1 && log "Changed primary group of system account $u from privileged GID $g to nogroup"
  fi
done < <(find_priv_primary)
# A group with the SAME GID as sudo/adm/shadow/... gives its members those rights under another name
while IFS=$'\t' read -r n gid pn; do
  warn "Group '$n' has GID $gid — the same as '$pn' — so its members ($(getent group "$n" | cut -d: -f4)) silently get '$pn' rights"
  if ask_yn "   Give group '$n' its own GID?"; then
    ng=$(awk -F: '{u[$3]=1} END{for (g = 1000; g < 60000; g++) if (!(g in u)) {print g; exit}}' /etc/group)
    groupmod -o -g "$ng" "$n" >>"$LOG" 2>&1 && log "Group $n moved from shared GID $gid to its own GID $ng" || warn "Could not change GID of $n"
  fi
done < <(find_priv_gid_clones)

# Admin groups: only authorized admins
for g in sudo admin wheel; do
  getent group "$g" >/dev/null || continue
  for m in $(group_members "$g"); do
    [[ $m == root ]] && continue
    in_list "$m" "${AUTH_ADMINS[@]}" || { gpasswd -d "$m" "$g" >>"$LOG" 2>&1 && log "Removed $m from admin group '$g'"; }
  done
done
# Other privileged groups (re-read the list: users were deleted / renumbered above)
mapfile -t HUMAN_USERS < <(human_users)
STD_REMOVE=(adm lpadmin root shadow disk kmem lxd docker)
ALL_REMOVE=(root shadow disk kmem)
for u in "${HUMAN_USERS[@]}"; do
  if in_list "$u" "${AUTH_ADMINS[@]}"; then grs=("${ALL_REMOVE[@]}"); else grs=("${STD_REMOVE[@]}"); fi
  for g in "${grs[@]}"; do
    user_in_group "$u" "$g" && gpasswd -d "$u" "$g" >>"$LOG" 2>&1 && log "Removed $u from privileged group '$g'"
  done
done
for u in "${AUTH_ADMINS[@]}"; do
  id "$u" &>/dev/null || continue
  id -nG "$u" | tr ' ' '\n' | grep -qx sudo || { usermod -aG sudo "$u" && log "Made $u an administrator (sudo group)"; }
done

for spec in "${GROUP_SPECS[@]}"; do
  g=${spec%%:*}; members=""; [[ $spec == *:* ]] && members=${spec#*:}
  [[ -z $g ]] && continue
  if in_list "$g" "${PRIV_GROUP_NAMES[@]}" lpadmin sambashare video input; then
    warn "Group '$g' is a privileged/system group — NOT adding members automatically (admins are handled above). Do it by hand if the README really says so."
    continue
  fi
  getent group "$g" >/dev/null || { groupadd "$g" && log "Created group $g"; }
  IFS=',' read -ra mm <<<"$members"; valid=()
  for m in "${mm[@]}"; do
    [[ -z $m ]] && continue
    if id "$m" &>/dev/null; then valid+=("$m"); else warn "Group $g: user '$m' doesn't exist — skipped"; fi
  done
  ((${#valid[@]})) || continue
  gid=$(getent group "$g" | cut -d: -f3); [[ $gid =~ ^[0-9]+$ ]] || continue
  if (( gid >= UID_MIN )); then
    # like 'gpasswd -M': the group ends up with EXACTLY the members the README lists
    gpasswd -M "$(IFS=,; echo "${valid[*]}")" "$g" >>"$LOG" 2>&1 && log "Group $g members set to exactly: ${valid[*]}"
  else
    for m in "${valid[@]}"; do usermod -aG "$g" "$m" && log "Added $m to group $g"; done
  fi
done

# Passwords + aging (chpasswd runs BEFORE the new PAM policy so it can't be rejected)
for u in "${AUTH_ALL[@]}"; do
  id "$u" &>/dev/null && is_human "$u" || continue
  [[ $u == "$MAIN_USER" && $CHANGE_MAIN_PW != true ]] && continue
  if echo "$u:$PW" | chpasswd >>"$LOG" 2>&1; then
    chage -M 90 -m 7 -W 7 "$u" >>"$LOG" 2>&1
    REAL_PW_CHANGED+=("$u")
  else warn "Could not set password for $u"; fi
done
((${#REAL_PW_CHANGED[@]})) && log "Secure password + aging (max 90/min 7/warn 7) set for: ${REAL_PW_CHANGED[*]}"

# Empty password fields
while IFS=: read -r name hash _; do
  [[ -n $hash || -z $name ]] && continue
  if is_human "$name" && [[ $name != "$MAIN_USER" ]]; then
    echo "$name:$PW" | chpasswd && log "User $name had NO password — set one"
  elif [[ $name != "$MAIN_USER" ]]; then
    passwd -l "$name" >>"$LOG" 2>&1 && log "System account $name had no password — locked"
  fi
done < <(cat /etc/shadow)
[[ -z $(getent shadow "$MAIN_USER" | cut -d: -f2) ]] && warn "YOUR account has an empty password. Set one with: passwd"
# System ("auto-created") accounts should be locked — their shadow field should start with ! or *
while IFS=: read -r name hash _; do
  [[ -z $name || $name == root ]] && continue
  sid=$(uid_of "$name") || continue
  (( sid < UID_MIN || sid > UID_MAX )) || continue
  is_human "$name" && continue
  pw_usable "$hash" || continue
  passwd -l "$name" >>"$LOG" 2>&1 && log "System account $name had a usable password — locked it"
done < <(cat /etc/shadow)

# Password aging for EVERY human account (min 7 / max 90 / warn 7). A password older than
# ~80 days gets its "last changed" date reset to today, so the new 90-day limit can't
# expire it mid-round (and, with the 30-day inactivity lock, lock the account).
today=$(( $(date +%s) / 86400 ))
for u in $(human_users); do
  last=$(getent shadow "$u" | cut -d: -f3)
  if [[ -z $last ]] || { [[ $last != 0 ]] && (( today - last > 80 )); }; then chage -d "$(date +%F)" "$u" >>"$LOG" 2>&1; fi
  chage -m 7 -M 90 -W 7 "$u" >>"$LOG" 2>&1
done
log "Password aging (min 7 / max 90 / warn 7 days) applied to every human account"

# System accounts with an interactive shell (an attacker gives "daemon" bash, then logs in via su/keys)
while IFS=$'\t' read -r n uid sh; do
  [[ $n == root ]] && continue
  in_list "$n" "${AUTH_ALL[@]}" && continue
  if [[ $n == postgres ]] && $NEED_PGSQL; then info "Keeping postgres's shell (PostgreSQL is required)"; continue; fi
  if ask_yn "System account '$n' (UID $uid) has an interactive shell ($sh). Change it to /usr/sbin/nologin?"; then
    usermod -s /usr/sbin/nologin "$n" >>"$LOG" 2>&1 && log "System account $n: shell set to /usr/sbin/nologin"
    pw_usable "$(getent shadow "$n" | cut -d: -f2)" && passwd -l "$n" >>"$LOG" 2>&1 && log "System account $n: password locked"
  fi
done < <(find_system_shells)

# Authorized users must still be able to log in (an image may lock/expire them or give them nologin)
for u in "${AUTH_ALL[@]}"; do
  id "$u" &>/dev/null || continue
  [[ $(passwd -S "$u" 2>/dev/null | awk '{print $2}') == L ]] && { warn "Authorized user $u is LOCKED"; ask_yn "   Unlock $u?" && usermod -U "$u" >>"$LOG" 2>&1 && log "Unlocked $u"; }
  exp=$(getent shadow "$u" | cut -d: -f8)
  if [[ $exp =~ ^[0-9]+$ ]] && (( exp <= today )); then warn "Authorized user $u's ACCOUNT has expired"; ask_yn "   Remove the expiry date for $u?" && chage -E -1 "$u" && log "Removed expiry date from $u"; fi
  sh=$(getent passwd "$u" | cut -d: -f7)
  if [[ $NOLOGIN_SHELLS == *" $sh "* ]]; then
    warn "Authorized user $u has shell $sh (can't log in)"
    ask_yn "   Give $u the normal shell /bin/bash?" && usermod -s /bin/bash "$u" && log "Set $u's shell to /bin/bash"
  fi
done

# Users hidden from the login screen (they still exist — this just helps with forensics questions)
{ echo "--- Accounts hidden from the login screen ---"
  grep -lsx 'SystemAccount=true' /var/lib/AccountsService/users/* 2>/dev/null | while read -r f; do is_human "${f##*/}" && echo "   [!] ${f##*/} (AccountsService SystemAccount=true)"; done
  grep -hsE '^[[:space:]]*hidden-(users|shells)[[:space:]]*=' /etc/lightdm/users.conf /etc/lightdm/lightdm.conf /etc/lightdm/lightdm.conf.d/*.conf 2>/dev/null | sed 's/^/   lightdm: /'
  echo; } >>"$REPORT"

{ echo "--- Accounts after changes ---"
  awk -F: -v min="$UID_MIN" '$3>=min || $3==0 {print "  " $1 "  uid=" $3 "  shell=" $7}' /etc/passwd
  echo "  sudo group: $(group_members sudo)"
  echo "  Odd usernames: ${BADNAMES[*]:-(none)}"
  echo "  Duplicate UIDs: $(awk -F: '{c[$3]++; n[$3]=n[$3] " " $1} END{for(u in c) if(c[u]>1) printf "%s(%s) ", u, n[u]}' /etc/passwd)"
  echo "  Non-default groups (GID>=1000 with no matching user):"
  awk -F: -v min="$UID_MIN" 'NR==FNR{u[$1]=1; next} $3>=min && $3<65534 && !u[$1] {print "     " $0}' /etc/passwd /etc/group
  echo; } >>"$REPORT"

#---------------------------- PASSWORD POLICY ---------------------------------
section "Password & lockout policy (login.defs + PAM)"
backup_file /etc/login.defs
for kv in "PASS_MAX_DAYS 90" "PASS_MIN_DAYS 7" "PASS_WARN_AGE 7" "LOGIN_RETRIES 3" "LOGIN_TIMEOUT 60"; do
  set_conf /etc/login.defs "${kv%% *}" "${kv#* }" $'\t'
done
grep -qE '^[[:space:]]*#?[[:space:]]*PASS_MIN_LEN[[:space:]]+[0-9]' /etc/login.defs \
  && sed -i -E 's/^[[:space:]]*#?[[:space:]]*PASS_MIN_LEN[[:space:]]+[0-9]+.*/PASS_MIN_LEN\t12/' /etc/login.defs
em=$(awk '/^[[:space:]]*ENCRYPT_METHOD/{print $2}' /etc/login.defs)
[[ -z $em || $em =~ ^(DES|MD5)$ ]] && set_conf /etc/login.defs ENCRYPT_METHOD SHA512 $'\t'
log "login.defs: max age 90, min age 7, warn 7 days, 3 login retries"

# Record suspicious PAM lines BEFORE regenerating (forensics + backdoor evidence)
{ echo "--- Suspicious PAM lines found (pam_permit 'sufficient' / pam_exec are classic backdoors) ---"
  grep -nHE '^[^#]*(sufficient[[:space:]]+pam_permit\.so|pam_exec\.so)' /etc/pam.d/* 2>/dev/null; echo; } >>"$REPORT"

is_installed libpam-pwquality || apt_install libpam-pwquality cracklib-runtime
HAVE_PWQ=false;      pam_module_exists pam_pwquality.so && HAVE_PWQ=true
HAVE_FAILLOCK=false; pam_module_exists pam_faillock.so  && HAVE_FAILLOCK=true
HAVE_PWHIST=false;   pam_module_exists pam_pwhistory.so && HAVE_PWHIST=true

# A planted profile in /usr/share/pam-configs would be put right back by pam-auth-update below
for f in /usr/share/pam-configs/*; do
  [[ -f $f ]] || continue
  case $(basename "$f") in faillock|faillock_notify) continue ;; esac
  pkg_owned "$f" && continue
  warn "PAM profile not installed by any package: $f"
  sed 's/^/        /' "$f" | head -12
  if ask_yn "   Quarantine it so pam-auth-update won't add it to the login stack? (yes unless you know what it is)"; then
    quarantine "$f" && log "Quarantined PAM profile $f"
  fi
done

if $HAVE_FAILLOCK; then
  cat >/usr/share/pam-configs/faillock <<'EOF'
Name: Lock accounts after repeated failed logins (pam_faillock)
Default: yes
Priority: 0
Auth-Type: Primary
Auth:
        [default=die]   pam_faillock.so authfail deny=3 unlock_time=600 fail_interval=900
EOF
  cat >/usr/share/pam-configs/faillock_notify <<'EOF'
Name: pam_faillock pre-check and reset counter on success
Default: yes
Priority: 1024
Auth-Type: Primary
Auth:
        requisite       pam_faillock.so preauth deny=3 unlock_time=600 fail_interval=900
Account-Type: Primary
Account:
        required        pam_faillock.so
EOF
  backup_file /etc/security/faillock.conf
  set_conf /etc/security/faillock.conf deny 3
  set_conf /etc/security/faillock.conf unlock_time 600
  set_conf /etc/security/faillock.conf fail_interval 900
  pam-auth-update --force --enable faillock faillock_notify >>"$LOG" 2>&1
else
  warn "pam_faillock.so not found (libpam-modules damaged?) — no account lockout configured."
  pam-auth-update --package --force >>"$LOG" 2>&1
fi
info "PAM common-* files regenerated cleanly with pam-auth-update (removes planted lines)"

CA=/etc/pam.d/common-auth; CPW=/etc/pam.d/common-password

# Null passwords must not authenticate
if [[ -n $(getent shadow "$MAIN_USER" | cut -d: -f2) ]]; then
  sed -i -E 's/[[:space:]]+nullok(_secure)?([[:space:]]|$)/\2/g' "$CA" && log "Removed 'nullok' — empty passwords can no longer log in"
  for pf in /etc/pam.d/*; do
    [[ -f $pf && $pf != "$CA" ]] && grep -qE '^[[:space:]]*[^#].*[[:space:]]nullok' "$pf" || continue
    backup_file "$pf"; sed -i -E '/^[[:space:]]*#/!s/[[:space:]]+nullok(_secure)?([[:space:]]|$)/\2/g' "$pf"
    log "Removed 'nullok' from $pf"
  done
fi

# Complexity
PWQ_ARGS="retry=3 minlen=12 difok=3 ucredit=-1 lcredit=-1 dcredit=-1 ocredit=-1 maxrepeat=3 usercheck=1 enforce_for_root"
if $HAVE_PWQ; then
  backup_file /etc/security/pwquality.conf
  for kv in "minlen 12" "dcredit -1" "ucredit -1" "lcredit -1" "ocredit -1" "difok 3" "maxrepeat 3" "usercheck 1" "enforcing 1" "retry 3"; do
    set_conf /etc/security/pwquality.conf "${kv%% *}" "${kv#* }"
  done
  grep -qE '^[[:space:]]*enforce_for_root' /etc/security/pwquality.conf || echo enforce_for_root >>/etc/security/pwquality.conf
  if grep -qE '^[[:space:]]*password[[:space:]].*pam_pwquality\.so' "$CPW"; then
    sed -i -E "s/^([[:space:]]*password[[:space:]]+(\[[^]]*\]|[^[:space:]]+)[[:space:]]+pam_pwquality\.so).*/\1 $PWQ_ARGS/" "$CPW"
  else
    insert_before_first "$CPW" '^[[:space:]]*password[[:space:]].*pam_unix\.so' "password	requisite	pam_pwquality.so $PWQ_ARGS"
  fi
else
  warn "libpam-pwquality couldn't be installed (offline?) — password complexity NOT enforced. Run: apt install libpam-pwquality, then re-run."
fi
AUTHTOK=""; grep -qE 'pam_pwquality\.so' "$CPW" && AUTHTOK=" use_authtok"

# Password history
touch /etc/security/opasswd; chown root:root /etc/security/opasswd; chmod 600 /etc/security/opasswd
if $HAVE_PWHIST && ! grep -q pam_pwhistory "$CPW"; then
  insert_before_first "$CPW" '^[[:space:]]*password[[:space:]].*pam_unix\.so' "password	requisite	pam_pwhistory.so remember=5 enforce_for_root${AUTHTOK}"
fi
grep -q pam_pwhistory "$CPW" && sed -i -E '/pam_pwhistory\.so/{s/remember=[0-9]+/remember=5/; /remember=/!s/$/ remember=5/}' "$CPW"
# pam_unix: remember + minlen (some scoring checks look here), strong hashing (Debian uses yescrypt)
sed -i -E '/^[[:space:]]*password[[:space:]].*pam_unix\.so/{s/remember=[0-9]+/remember=5/; /remember=/!s/$/ remember=5/; /minlen=/!s/$/ minlen=12/}' "$CPW"
sed -i -E '/^[[:space:]]*password[[:space:]].*pam_unix\.so/{/ucredit=/!s/$/ ucredit=-1/; /lcredit=/!s/$/ lcredit=-1/; /dcredit=/!s/$/ dcredit=-1/; /ocredit=/!s/$/ ocredit=-1/}' "$CPW"
sed -i -E '/^[[:space:]]*password[[:space:]].*pam_unix\.so/{s/[[:space:]]+(md5|bigcrypt)([[:space:]]|$)/\2/g}' "$CPW"
grep -qE '^[[:space:]]*password[[:space:]].*pam_unix\.so.*(sha512|yescrypt)' "$CPW" \
  || sed -i -E '/^[[:space:]]*password[[:space:]].*pam_unix\.so/s/$/ sha512/' "$CPW"

# Comment out "auth sufficient pam_permit.so" backdoors in any service file
for f in /etc/pam.d/*; do
  [[ -f $f ]] || continue
  if grep -qE '^[[:space:]]*auth[[:space:]]+sufficient[[:space:]]+pam_permit\.so' "$f"; then
    sed -i -E 's/^([[:space:]]*auth[[:space:]]+sufficient[[:space:]]+pam_permit\.so.*)$/# \1   # BACKDOOR disabled by CP script/' "$f"
    warn "Disabled PAM backdoor 'auth sufficient pam_permit.so' in $f (lets anyone log in with any password)"
  fi
done
# Other ways a PAM line can skip the password check
while IFS=$'\t' read -r loc why txt; do
  f=${loc%:*}; n=${loc##*:}
  warn "PAM: $loc — $why"; echo "        $txt"
  review "[!] PAM $loc: $why: $txt"
  if ask_yn "   Comment out this line? (yes unless you know why it's there)"; then
    backup_file "$f"; snapp=$(snapshot /etc/pam.d)
    sed -i "${n}s/^/# disabled by CP script: /" "$f"
    if pam_sanity_ok; then log "Disabled PAM line $loc"; else restore_snapshot "$snapp"; warn "Undid the change to $f (PAM check failed)"; fi
    rm -rf "$snapp"
  fi
done < <(find_pam_backdoors /etc/pam.d/*)
mapfile -t BADPAM < <(find_unowned_pam_modules)
for m in "${BADPAM[@]}"; do
  warn "PAM module not installed by any package: $m (a planted/trojaned module) — used in: $(grep -lsF "${m##*/}" /etc/pam.d/* | tr '\n' ' ')"
  review "[!] Unpackaged PAM module $m — remove the pam.d lines that load it, then quarantine it"
done
PAMMOD=$(dpkg --verify libpam-modules libpam-modules-bin libpam-runtime libpam0g 2>/dev/null | grep -vE '[[:space:]]c[[:space:]]+/' | grep -E '/(security|sbin|bin)/')
if [[ -n $PAMMOD ]]; then
  warn "PAM program/module files no longer match their package (trojaned?):"; sed 's/^/        /' <<<"$PAMMOD"
  if ask_yn "   Reinstall the PAM packages from the repository?"; then
    wait_for_apt; apt-get install --reinstall "${APT_OPTS[@]}" libpam-modules libpam-modules-bin >>"$LOG" 2>&1 && log "Reinstalled PAM modules"
  fi
fi

if pam_sanity_ok; then
  log "PAM: complexity (12+ chars, upper/lower/digit/symbol), history (5), lockout (3 tries in 15 min -> locked 10 min) configured"
  $HAVE_FAILLOCK && info "Unlock a locked user with:  sudo faillock --user NAME --reset"
else
  cp -a "$BACKUP/pam.d.orig/." /etc/pam.d/
  warn "PAM check FAILED — restored original /etc/pam.d so nobody gets locked out. Configure password policy manually."
fi

#--------------------------------- SUDOERS ------------------------------------
section "sudoers"
if ! command -v visudo >/dev/null 2>&1; then
  warn "sudo is not installed (and couldn't be installed) — sudoers hardening skipped. Fix: apt install sudo"
else
sudoers_apply() { # FILE SEDSCRIPT DESCRIPTION — only applied if visudo validates it
  local f=$1 tmp; tmp=$(mktemp)
  cp "$f" "$tmp"; sed -i -E "$2" "$tmp"
  if cmp -s "$f" "$tmp"; then rm -f "$tmp"; return 1; fi
  if visudo -cf "$tmp" >/dev/null 2>&1; then cat "$tmp" >"$f"; log "$3 ($f)"; rm -f "$tmp"; return 0; fi
  warn "Skipped sudoers edit in $f — it would have broken sudo"; rm -f "$tmp"; return 1
}
SUDO_SEEN=(); mapfile -t SUDO_FILES < <(sudoers_files /etc/sudoers)
for f in "${SUDO_FILES[@]}"; do
  [[ $f == /etc/sudoers || $f == /etc/sudoers.d/* ]] && continue
  warn "sudoers includes a file OUTSIDE /etc/sudoers.d: $f (a classic place to hide sudo rules) — its rules are checked below"
done
for f in "${SUDO_FILES[@]}"; do
  sudoers_apply "$f" 's/NOPASSWD:[[:space:]]*//g' "Removed NOPASSWD (sudo now requires a password)"
  sudoers_apply "$f" 's/,[[:space:]]*!authenticate//g; s/!authenticate[[:space:]]*,[[:space:]]*//g; s/^([[:space:]]*Defaults[^[:space:]]*[[:space:]]+)!authenticate[[:space:]]*$/# \1!authenticate  # disabled by CP script/' \
    "Removed '!authenticate' (sudo now requires a password)"
  # env_keep += "LD_PRELOAD" lets any sudo-allowed command load attacker code as root;
  # !env_reset keeps the whole user environment. targetpw/rootpw = sudo asks for ROOT's password.
  sudoers_apply "$f" '/^[[:space:]]*Defaults.*(env_keep|env_check).*(LD_PRELOAD|LD_LIBRARY_PATH|LD_AUDIT|PYTHONPATH|PYTHONSTARTUP|PERL5LIB|PERL5OPT|RUBYLIB|BASH_ENV|NODE_OPTIONS|"ENV"|[[:space:]]ENV[[:space:]"=])/s/^/# disabled by CP script: /' \
    "Disabled a Defaults env_keep line that passes loader/interpreter variables (LD_PRELOAD etc.) through sudo"
  sudoers_apply "$f" '/^[[:space:]]*Defaults[^#]*(!env_reset|[[:space:],]targetpw|[[:space:],]rootpw|[[:space:],]runaspw|!use_pty|[[:space:]]setenv)/s/^/# disabled by CP script: /' \
    "Disabled an unsafe Defaults line (!env_reset / targetpw / rootpw / setenv)"
done
# Grants to people/groups that shouldn't have them
for f in "${SUDO_FILES[@]}"; do
  while IFS=: read -r n rest; do
    who=$(awk '{print $1}' <<<"$rest")
    [[ $who == root || $who == %sudo || $who == %admin ]] && continue
    if [[ $who == %* ]] || [[ $who == ALL ]] || ! in_list "$who" "${AUTH_ADMINS[@]}"; then
      echo "${Y}   $f line $n:${N} $rest"
      if ask_yn "Disable this sudo rule? (grants admin rights to '$who', who is not an authorized admin)"; then
        sudoers_apply "$f" "${n}s/^/# disabled by CP script: /" "Disabled sudo rule for $who"
      else review "sudo rule kept: $f:$n: $rest"; fi
    fi
  done < <(awk '{t=$0; sub(/^[[:space:]]+/,"",t)}
                t=="" || t ~ /^#/ || t ~ /^@include/ || t ~ /^(Defaults|User_Alias|Runas_Alias|Host_Alias|Cmnd_Alias|Cmd_Alias)/ {next}
                t ~ /=/ {print NR ":" $0}' "$f")
done
# /etc/sudoers must still read /etc/sudoers.d (our hardening file lives there)
grep -qE '^[[:space:]]*[@#]includedir[[:space:]]+/etc/sudoers\.d' /etc/sudoers \
  || sudoers_apply /etc/sudoers '$a @includedir /etc/sudoers.d' "Restored missing '@includedir /etc/sudoers.d'"
# The sudo group must keep admin rights — attackers delete this rule so real admins lose sudo
SUDO_GROUP_RULE=""
grep -hqE '^[[:space:]]*%sudo[[:space:]]+ALL[[:space:]]*=' /etc/sudoers /etc/sudoers.d/* 2>/dev/null || SUDO_GROUP_RULE='%sudo   ALL=(ALL:ALL) ALL'
chown root:root "${SUDO_FILES[@]}"; chmod 440 "${SUDO_FILES[@]}"
# Hardening Defaults (logged, pty-isolated, no password echo, short timeout).
SUDOH=/etc/sudoers.d/99-cp-hardening
cat >"$SUDOH" <<'SUDOEOF'
# Added by CyberPatriot hardening script
Defaults        env_reset
Defaults        mail_badpass
Defaults        secure_path="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
Defaults        use_pty
Defaults        logfile="/var/log/sudo.log"
Defaults        !visiblepw
Defaults        always_set_home
Defaults        timestamp_timeout=15
Defaults        passwd_tries=3
Defaults        passwd_timeout=1
SUDOEOF
[[ -n $SUDO_GROUP_RULE ]] && echo "$SUDO_GROUP_RULE" >>"$SUDOH"
chmod 440 "$SUDOH"
if visudo -cf "$SUDOH" >/dev/null 2>&1; then
  log "sudoers hardening: use_pty, command logging (/var/log/sudo.log), no visible password, 15-min timeout"
  [[ -n $SUDO_GROUP_RULE ]] && warn "The '%sudo ALL=(ALL:ALL) ALL' rule was missing (admins had no sudo) — restored it"
else rm -f "$SUDOH"; warn "sudoers hardening drop-in failed validation — skipped"; fi

if ! visudo -c >>"$LOG" 2>&1; then
  [[ -f $BACKUP/sudoers.orig ]] && cp -a "$BACKUP/sudoers.orig" /etc/sudoers
  [[ -d $BACKUP/sudoers.d.orig ]] && cp -a "$BACKUP/sudoers.d.orig/." /etc/sudoers.d/
  warn "sudoers failed validation — restored originals"
fi
{ echo "--- Active sudoers rules ---"; grep -hvE '^[[:space:]]*(#|$)' "${SUDO_FILES[@]}" "$SUDOH" 2>/dev/null | sed 's/^/   /'; echo; } >>"$REPORT"
fi

# Lock root ONLY once sudo really gives you full admin rights — on Debian, root may be your
# only way back in. ('sudo -l -U' asks sudo itself, so a deleted %sudo rule is caught too.)
if command -v sudo >/dev/null 2>&1 && sudo -l -U "$MAIN_USER" 2>/dev/null | grep -qE "$SUDO_ALL_RE"; then
  passwd -l root >>"$LOG" 2>&1 && log "Root account password locked (use sudo)"
else
  warn "Root was NOT locked: sudo doesn't give $MAIN_USER full admin rights yet. Fix sudo first, then run: passwd -l root"
fi

#--------------------- OTHER ADMIN-RIGHTS BACKDOORS ---------------------------
section "Other admin-rights backdoors (sudo check, polkit, doas, capabilities, shells)"
# 1) Ask sudo ITSELF who can run what. This catches every trick at once: aliases, odd include
#    files, group-name and GID games, rules for users that exist only via NSS...
if command -v sudo >/dev/null 2>&1; then
  SC=0
  while IFS=$'\t' read -r n rule; do
    in_list "$n" "${AUTH_ADMINS[@]}" && continue
    ((SC++))
    warn "sudo still lets '$n' (NOT an authorized admin) run: $rule"
    review "      find the rule:  sudo -l -U $n   and   grep -rn -e '$n' -e '%' ${SUDO_FILES[*]}"
  done < <(find_sudo_capable)
  ((SC)) && warn "Fix the rules above with visudo, then re-check with: sudo -l -U NAME" || log "sudo check: only authorized administrators can use sudo"
fi

# 2) polkit: rules that make GUI/pkexec admin prompts pass without a password, or add admins
PK_FILES=()
while IFS= read -r f; do
  [[ -f $f ]] || continue
  if ! pkg_owned "$f"; then PK_FILES+=("$f")
  elif grep -qE 'unix-user:|polkit\.Result\.YES|Result(Any|Inactive|Active)=yes' "$f" && pkg_file_modified "$f"; then PK_FILES+=("$f"); fi
done < <(find /etc/polkit-1 /var/lib/polkit-1 /usr/share/polkit-1/rules.d /usr/local/share/polkit-1 -xdev -type f \
           \( -name '*.rules' -o -name '*.pkla' -o -name '*.conf' \) 2>/dev/null)
PKCH=0
for f in "${PK_FILES[@]}"; do
  if grep -qE 'polkit\.Result\.YES|Result(Any|Inactive|Active)[[:space:]]*=[[:space:]]*yes|AdminIdentities.*unix-user|addAdminRule' "$f"; then
    warn "polkit rule that grants rights without a password / adds admins (not from a package, or modified): $f"
    grep -nE 'Identity|Result|AdminIdentities|return|addAdminRule|subject' "$f" | head -8 | sed 's/^/        /'
    review "[!] polkit backdoor candidate: $f"
    ask_yn "   Quarantine it?" && quarantine "$f" && { log "Quarantined polkit rule $f"; ((PKCH++)); }
  else review "Unpackaged polkit file (no grant found — check it): $f"; fi
done
((PKCH)) && run systemctl try-restart polkit
{ echo "--- polkit admin identities (who counts as 'admin' for GUI password prompts) ---"
  grep -hsE 'AdminIdentities|addAdminRule' -A3 /etc/polkit-1/localauthority.conf.d/* /etc/polkit-1/rules.d/* /usr/share/polkit-1/rules.d/* 2>/dev/null | sed 's/^/   /'
  echo; } >>"$REPORT"

# 3) doas: a second "sudo" that none of the sudoers checks look at
for f in /etc/doas.conf /usr/local/etc/doas.conf; do
  [[ -f $f ]] || continue
  warn "doas is configured ($f) — a second sudo that the sudoers checks don't see:"
  grep -vE '^[[:space:]]*(#|$)' "$f" | sed 's/^/        /'
  ask_yn "   Quarantine $f? (yes unless the README needs doas)" && quarantine "$f" && log "Quarantined $f"
done

# 4) File capabilities: cap_setuid on python/perl/vim/tar = a root shell with no SUID bit to find
command -v getcap >/dev/null 2>&1 || apt_install libcap2-bin >/dev/null 2>&1
NEVER_CAP_RE='/((ba|da|z|k|c|tc|fi|r)?sh|python[0-9.]*|perl[0-9.]*|ruby[0-9.]*|php[0-9.]*|node(js)?|lua[0-9.]*|tclsh[0-9.]*|gdb|vim?|vim\.[a-z]+|nano|emacs|less|more|g?awk|mawk|sed|find|tar|cp|mv|dd|env|xargs|rsync|curl|wget|nc(\.[a-z]+)?|ncat|netcat|socat|nmap|tcpdump|openssl|base64|zip|unzip|git|make|docker|busybox|chmod|chown|install|tee)$'
CAPN=0
while IFS=$'\t' read -r f caps; do
  grep -qE -- "$DANGER_CAPS_RE" <<<"$caps" || continue
  rf=$(readlink -f -- "$f")
  if [[ $rf =~ $NEVER_CAP_RE ]] || ! pkg_owned "$rf"; then
    warn "Capability backdoor: $f has '$caps' (root powers without a SUID bit)"
    if [[ $rf =~ $NEVER_CAP_RE ]] || ask_yn "   Remove the capabilities from $f? (no package installed it)"; then
      setcap -r "$rf" 2>>"$LOG" && { log "Removed capabilities ($caps) from $rf"; ((CAPN++)); }
    fi
  else review "Capabilities on a packaged file (normally fine): $f  $caps"; fi
done < <(find_file_caps)
((CAPN)) || info "No capability backdoors found."
{ echo "--- All file capabilities (getcap -r) ---"; find_file_caps | sed $'s/\t/  /; s/^/   /'; echo; } >>"$REPORT"

# 5) Shells: rogue /etc/shells entries, and a "nologin" that's really a shell
if [[ -f /etc/shells ]]; then
  mapfile -t SHL </etc/shells
  for sh in "${SHL[@]}"; do
    [[ -z $sh || $sh == \#* ]] && continue
    [[ -e $sh ]] && pkg_owned "$(readlink -f -- "$sh")" && continue
    warn "/etc/shells lists '$sh' — it doesn't exist or no package installed it"
    if ask_yn "   Remove it from /etc/shells?"; then backup_file /etc/shells; comment_line /etc/shells "$sh" "removed by CP script"; log "Removed $sh from /etc/shells"; fi
  done
fi
BAD_BINS=()
for b in /usr/sbin/nologin /bin/false /bin/true /bin/bash /bin/dash /usr/bin/sudo /bin/su /usr/bin/passwd /usr/sbin/sshd /bin/login /usr/bin/login; do
  [[ -e $b ]] || continue
  rb=$(readlink -f -- "$b")
  case $b in */nologin|*/false|*/true)
    if [[ ${rb##*/} != "${b##*/}" ]]; then
      warn "$b is really $rb — a renamed program (every 'locked' account can log in!)"; BAD_BINS+=("$(pkg_of "$b")"); continue
    fi ;;
  esac
  if pkg_file_modified "$b"; then warn "$b does NOT match its package (replaced / trojaned)"; BAD_BINS+=("$(pkg_of "$b")"); fi
done
mapfile -t BAD_BINS < <(printf '%s\n' "${BAD_BINS[@]}" | awk 'NF && !s[$0]++')
if ((${#BAD_BINS[@]})) && ask_yn "Reinstall ${BAD_BINS[*]} from the repository (restores the real programs)?"; then
  wait_for_apt; apt-get install --reinstall "${APT_OPTS[@]}" "${BAD_BINS[@]}" >>"$LOG" 2>&1 && log "Reinstalled ${BAD_BINS[*]}" || warn "Reinstall failed (offline?)"
fi

#------------------------------- LOGIN SCREEN ---------------------------------
section "Login screen (auto-login, guest, root login)"
if [[ -d /etc/gdm3 ]]; then
  # Debian's GDM reads /etc/gdm3/daemon.conf (Ubuntu renamed it custom.conf — also fixed if present)
  GDMCONFS=(/etc/gdm3/daemon.conf); [[ -f /etc/gdm3/custom.conf ]] && GDMCONFS+=(/etc/gdm3/custom.conf)
  for G3 in "${GDMCONFS[@]}"; do
    backup_file "$G3"
    ini_set "$G3" daemon AutomaticLoginEnable false
    ini_set "$G3" daemon TimedLoginEnable false
    ini_set "$G3" daemon AutomaticLogin ""
    ini_set "$G3" daemon TimedLogin ""
    ini_set "$G3" security AllowRoot false
    ini_set "$G3" security DisallowTCP true
  done
  GD=/etc/gdm3/greeter.dconf-defaults; backup_file "$GD"
  ini_set "$GD" "org/gnome/login-screen" disable-user-list true
  ini_set "$GD" "org/gnome/login-screen" disable-restart-buttons true
  # compile the greeter settings (the safe half of 'dpkg-reconfigure gdm3' — offered in full at the end)
  [[ -x /usr/share/gdm/generate-config ]] && run /usr/share/gdm/generate-config
  log "GDM (${GDMCONFS[*]}): auto/timed login off, root login off, user list + restart buttons hidden (applies after reboot)"
fi
if [[ -d /etc/lightdm ]] || is_installed lightdm; then
  LD=/etc/lightdm/lightdm.conf; backup_file "$LD"
  secs=("Seat:*"); grep -q '^\[SeatDefaults\]' "$LD" 2>/dev/null && secs+=("SeatDefaults")
  for s in "${secs[@]}"; do
    ini_set "$LD" "$s" allow-guest false
    ini_set "$LD" "$s" greeter-allow-guest false
    ini_set "$LD" "$s" autologin-guest false
    ini_set "$LD" "$s" autologin-user ""
    ini_set "$LD" "$s" autologin-user-timeout 0
    ini_set "$LD" "$s" greeter-hide-users true
    ini_set "$LD" "$s" greeter-show-manual-login true
  done
  for f in /etc/lightdm/lightdm.conf.d/*.conf /usr/share/lightdm/lightdm.conf.d/*.conf; do
    [[ -f $f ]] || continue
    if grep -qE '^[[:space:]]*(autologin-user[[:space:]]*=[[:space:]]*[^[:space:]]|allow-guest[[:space:]]*=[[:space:]]*true)' "$f"; then
      backup_file "$f"; sed -i -E 's/^([[:space:]]*(autologin-user[[:space:]]*=|allow-guest[[:space:]]*=[[:space:]]*true).*)$/# \1  # disabled by CP script/' "$f"
      log "Disabled auto-login/guest override in $f"
    fi
  done
  log "LightDM: guest account and auto-login disabled (applies at next login)"
fi
if is_installed sddm; then
  SD=/etc/sddm.conf; backup_file "$SD"
  ini_set "$SD" Autologin User ""
  ini_set "$SD" Autologin Session ""
  for f in /etc/sddm.conf.d/*.conf; do
    [[ -f $f ]] && grep -qE '^[[:space:]]*User[[:space:]]*=[[:space:]]*[^[:space:]]' "$f" \
      && { backup_file "$f"; sed -i -E 's/^([[:space:]]*User[[:space:]]*=.*)$/# \1  # disabled by CP script/' "$f"; log "Disabled SDDM auto-login in $f"; }
  done
  log "SDDM: auto-login disabled"
fi

#-------------------------- ADVANCED LOGIN CONFIGS ----------------------------
section "Advanced login hardening (su, idle timeout, banners)"
# Authorized-use banners (also referenced by the SSH 'Banner' directive)
BANNER='Authorized access only. All activity is logged and monitored. Disconnect now if you are not an authorized user.'
for b in /etc/issue /etc/issue.net; do printf '%s\n' "$BANNER" >"$b"; chmod 644 "$b"; chown root:root "$b"; done
# Strip kernel-version disclosure from the dynamic MOTD
[[ -x /etc/update-motd.d/10-uname ]] && chmod -x /etc/update-motd.d/10-uname 2>/dev/null
log "Legal login banner set in /etc/issue and /etc/issue.net"

# Restrict 'su' to members of the sudo group (pam_wheel) so a standard user can't escalate.
# Debian's /etc/pam.d/su has several commented pam_wheel examples; only the first
# "required" one becomes active, placed after pam_rootok so root can still su.
SU=/etc/pam.d/su
WHEEL_LINE='auth       required   pam_wheel.so use_uid group=sudo'
if [[ -f $SU ]] && pam_module_exists pam_wheel.so; then
  backup_file "$SU"
  if grep -qE '^[[:space:]]*auth[[:space:]]+sufficient[[:space:]]+pam_wheel\.so.*trust' "$SU"; then
    warn "/etc/pam.d/su had 'pam_wheel.so trust' (passwordless su for a group) — disabled"
  fi
  awk -v wl="$WHEEL_LINE" '
    /^[[:space:]]*auth[[:space:]]+sufficient[[:space:]]+pam_wheel\.so.*trust/ { print "# " $0 "   # disabled by CP script"; next }
    !done && /^[[:space:]]*#?[[:space:]]*auth[[:space:]]+required[[:space:]]+pam_wheel\.so/ && !/deny/ { print wl; done=1; next }
    { print }' "$SU" >"$SU.cptmp"
  if ! grep -qxF "$WHEEL_LINE" "$SU.cptmp"; then
    awk -v wl="$WHEEL_LINE" '{ print } !d && /^[[:space:]]*auth[[:space:]].*pam_rootok\.so/ { print wl; d=1 }' "$SU.cptmp" >"$SU.cptmp2" \
      && mv "$SU.cptmp2" "$SU.cptmp"
  fi
  if grep -qxF "$WHEEL_LINE" "$SU.cptmp"; then cat "$SU.cptmp" >"$SU"; log "su restricted to members of the 'sudo' group (pam_wheel)"
  else warn "Couldn't place pam_wheel in $SU (no pam_rootok line?) — left unchanged"; fi
  rm -f "$SU.cptmp" "$SU.cptmp2"
fi

# Idle-session auto-logout (15 min) for interactive shells
cat >/etc/profile.d/99-cp-autologout.sh <<'TMOUTEOF'
# Auto-logout idle shells (CyberPatriot hardening)
if [ -z "${TMOUT:-}" ]; then
  TMOUT=900
  readonly TMOUT 2>/dev/null || true
  export TMOUT
fi
TMOUTEOF
chmod 644 /etc/profile.d/99-cp-autologout.sh
log "Idle shells auto-logout after 15 minutes"

# login.defs: strong hashing cost + sane account defaults
set_conf /etc/login.defs SHA_CRYPT_MIN_ROUNDS 65536 $'\t'
set_conf /etc/login.defs USERGROUPS_ENAB yes $'\t'
set_conf /etc/login.defs DEFAULT_HOME no $'\t'
set_conf /etc/login.defs LOG_UNKFAIL_ENAB no $'\t'

# securetty: Debian 12 normally has none; if one was planted, strip network ttys from it
if [[ -f /etc/securetty ]]; then
  backup_file /etc/securetty
  sed -i -E '/^[[:space:]]*(pts\/?[0-9]*|ssh)[[:space:]]*$/d' /etc/securetty
  info "Removed any pts/ssh entries from /etc/securetty"
fi

{ echo "--- Login config summary ---"
  echo "   su group       : $(getent group sudo | cut -d: -f4)"
  echo "   TMOUT          : 900s (idle auto-logout)"
  echo "   Password aging : $(awk '/^PASS_MAX_DAYS/{print $2}' /etc/login.defs) max / $(awk '/^PASS_MIN_DAYS/{print $2}' /etc/login.defs) min days"
  echo; } >>"$REPORT"

#-------------------------------- FIREWALL ------------------------------------
section "Firewall (UFW)"
is_installed ufw || apt_install ufw
ssh_ports() {
  local p; p=$(mkdir -p /run/sshd; sshd -T 2>/dev/null | awk '$1=="port"{print $2}' | sort -u)
  [[ -z $p ]] && p=$(awk 'tolower($1)=="port"{print $2}' /etc/ssh/sshd_config 2>/dev/null)
  echo "${p:-22}"
}
if command -v ufw >/dev/null; then
  # Debian's nftables.service runs "flush ruleset" when it starts — at boot that would
  # wipe UFW's rules. firewalld would fight UFW too. Turn them off BEFORE enabling UFW.
  for fw in nftables firewalld; do
    if systemctl is-enabled --quiet "$fw" 2>/dev/null || systemctl is-active --quiet "$fw" 2>/dev/null; then
      run systemctl disable --now "$fw"
      log "Disabled $fw.service (it would override/flush UFW's rules)"
      review "Note: $fw.service was enabled and has been disabled so UFW is the only firewall."
    fi
  done
  { echo "--- UFW rules BEFORE the script (look for odd 'allow' ports) ---"; ufw status numbered 2>&1
    echo "--- Raw firewall rules (iptables-save / nft) BEFORE the script ---"
    { iptables-save 2>/dev/null; nft list ruleset 2>/dev/null; } | head -150 | sed 's/^/   /'; echo; } >>"$REPORT"
  for uf in /etc/ufw/before.rules /etc/ufw/before6.rules /etc/ufw/after.rules /etc/ufw/after6.rules /etc/ufw/user.rules /etc/ufw/user6.rules; do
    [[ -f $uf ]] && grep -nE 'ACCEPT' "$uf" 2>/dev/null | grep -E -- '--dport|-s [0-9]' | grep -vE 'dport (67|68|546|547|5353|1900)\b' | sed "s|^|   $uf:|"
  done >"$BACKUP/ufw-accepts.txt"
  if [[ -s $BACKUP/ufw-accepts.txt ]]; then review "--- ACCEPT rules found in UFW's rule files (planted open ports?) ---"; cat "$BACKUP/ufw-accepts.txt" >>"$REPORT"; review ""; fi
  OLD_RULES=$(ufw status numbered 2>/dev/null | grep -cE '^\[ *[0-9]+\]')
  if (( OLD_RULES > 0 )); then
    echo "${Y}   UFW already has $OLD_RULES rule(s):${N}"; ufw status numbered 2>/dev/null | grep -E '^\[' | sed 's/^/      /'
    if ask_yn "   Reset UFW (delete ALL these rules — backed up by ufw — then add back only what the README needs)?"; then
      run ufw --force reset && log "UFW reset — removed $OLD_RULES pre-existing rule(s) (an attacker's 'allow' ports go with them)"
    fi
  fi
  [[ -f /etc/default/ufw ]] && sed -i 's/^IPV6=.*/IPV6=yes/' /etc/default/ufw
  run ufw default deny incoming; run ufw default allow outgoing; run ufw default deny routed
  allow() { run ufw allow "$@" && info "Firewall allows $*"; }
  if $NEED_SSH;   then for p in $(ssh_ports); do allow "$p/tcp"; done; fi
  if $NEED_FTP;   then allow 20/tcp; allow 21/tcp
    pmin=$(awk -F= '/^pasv_min_port/{print $2}' /etc/vsftpd.conf 2>/dev/null); pmax=$(awk -F= '/^pasv_max_port/{print $2}' /etc/vsftpd.conf 2>/dev/null)
    [[ -n $pmin && -n $pmax ]] && allow "$pmin:$pmax/tcp"; fi
  if $NEED_SAMBA; then allow 137/udp; allow 138/udp; allow 139/tcp; allow 445/tcp; fi
  if $NEED_WEB;   then allow 80/tcp; allow 443/tcp; fi
  if $NEED_DNS;   then allow 53/tcp; allow 53/udp; fi
  if $NEED_MAIL;  then for p in 25 465 587 110 995 143 993; do allow "$p/tcp"; done; fi
  if $NEED_NFS;   then allow 2049; allow 111; fi
  if $NEED_TELNET; then allow 23/tcp; fi
  if $NEED_VNC;   then allow 5900/tcp; allow 3389/tcp; fi
  if $DB_REMOTE;  then $NEED_MYSQL && allow 3306/tcp; $NEED_PGSQL && allow 5432/tcp; fi
  run ufw logging on
  run ufw --force enable
  run systemctl enable ufw
  if ufw status | grep -q "Status: active"; then log "UFW firewall enabled (deny incoming by default, only required services allowed)"
  else warn "UFW did not enable — check 'sudo ufw status'"; fi
else
  warn "UFW is not installed and couldn't be installed (APT broken/offline?) — NO firewall configured."
fi

#--------------------------------- SYSCTL -------------------------------------
section "Kernel & network hardening (sysctl)"
DOCKER_NEEDED=false; for e in "${SERVER_KEEP[@]}"; do [[ ${e%%|*} == docker.io ]] && DOCKER_NEEDED=true; done
backup_file /etc/sysctl.conf /etc/sysctl.d
CPSYSCTL=/etc/sysctl.d/99-zzz-cyberpatriot.conf   # sorts after 99-sysctl.conf
rm -f /etc/sysctl.d/99-cyberpatriot.conf

SYSCTLS=(
  # --- address space / kernel hardening ---
  "kernel.randomize_va_space=2"          # full ASLR
  "kernel.dmesg_restrict=1"              # hide kernel log from non-root
  "kernel.kptr_restrict=1"               # hide kernel pointers (CIS L1 = 1)
  "kernel.yama.ptrace_scope=1"           # restrict ptrace to child procs
  "kernel.sysrq=0"                       # disable magic SysRq key
  "kernel.core_uses_pid=1"
  "kernel.kexec_load_disabled=1"         # block loading a new kernel at runtime
  "kernel.unprivileged_bpf_disabled=1"   # no unprivileged eBPF
  "dev.tty.ldisc_autoload=0"             # no auto-loading old TTY line disciplines (kernel exploit path)
  "net.core.bpf_jit_harden=2"
  "fs.suid_dumpable=0"                   # no core dumps from setuid programs
  "fs.protected_hardlinks=1"
  "fs.protected_symlinks=1"
  "fs.protected_fifos=2"
  "fs.protected_regular=2"
  # --- IPv4 network ---
  "net.ipv4.ip_forward=0"                # not a router
  "net.ipv4.tcp_syncookies=1"            # SYN-flood protection
  "net.ipv4.tcp_max_syn_backlog=20480"
  "net.ipv4.tcp_synack_retries=2"
  "net.ipv4.tcp_syn_retries=5"
  "net.ipv4.tcp_rfc1337=1"               # protect against TIME-WAIT assassination
  "net.ipv4.conf.all.rp_filter=1"        # reverse-path (anti-spoof) filter
  "net.ipv4.conf.default.rp_filter=1"
  "net.ipv4.conf.all.accept_source_route=0"
  "net.ipv4.conf.default.accept_source_route=0"
  "net.ipv4.conf.all.accept_redirects=0"
  "net.ipv4.conf.default.accept_redirects=0"
  "net.ipv4.conf.all.secure_redirects=0"
  "net.ipv4.conf.default.secure_redirects=0"
  "net.ipv4.conf.all.send_redirects=0"
  "net.ipv4.conf.default.send_redirects=0"
  "net.ipv4.conf.all.log_martians=1"
  "net.ipv4.conf.default.log_martians=1"
  "net.ipv4.icmp_echo_ignore_broadcasts=1"
  "net.ipv4.icmp_ignore_bogus_error_responses=1"
  # --- IPv6 network ---
  "net.ipv6.conf.all.forwarding=0"
  "net.ipv6.conf.all.accept_source_route=0"
  "net.ipv6.conf.default.accept_source_route=0"
  "net.ipv6.conf.all.accept_redirects=0"
  "net.ipv6.conf.default.accept_redirects=0"
  "net.ipv6.conf.all.accept_ra=0"
  "net.ipv6.conf.default.accept_ra=0"
  "net.ipv6.conf.all.router_solicitations=0"
  "net.ipv6.conf.default.router_solicitations=0"
  "net.ipv6.conf.all.accept_ra_rtr_pref=0"
  "net.ipv6.conf.default.accept_ra_rtr_pref=0"
  "net.ipv6.conf.all.accept_ra_pinfo=0"
  "net.ipv6.conf.default.accept_ra_pinfo=0"
  "net.ipv6.conf.all.accept_ra_defrtr=0"
  "net.ipv6.conf.default.accept_ra_defrtr=0"
  "net.ipv6.conf.all.autoconf=0"
  "net.ipv6.conf.default.autoconf=0"
  "net.ipv6.conf.all.dad_transmits=0"
  "net.ipv6.conf.default.dad_transmits=0"
  "net.ipv6.conf.default.max_addresses=1"
  # --- ARP / layer-2 anti-spoofing ---
  "net.ipv4.conf.all.arp_ignore=1"
  "net.ipv4.conf.all.arp_announce=2"
  "net.ipv4.conf.all.drop_gratuitous_arp=1"
  "net.ipv4.conf.all.proxy_arp=0"
  "net.ipv4.conf.default.proxy_arp=0"
  "net.ipv4.conf.all.shared_media=0"
  "net.ipv4.conf.default.shared_media=0"
  "net.ipv4.conf.all.mc_forwarding=0"
  "net.ipv4.conf.all.bootp_relay=0"
  # --- memory / misc ---
  "vm.mmap_min_addr=65536"
)
$DISABLE_IPV6 && SYSCTLS+=("net.ipv6.conf.all.disable_ipv6=1" "net.ipv6.conf.default.disable_ipv6=1" "net.ipv6.conf.lo.disable_ipv6=1")
if $DOCKER_NEEDED; then
  info "Docker is required: leaving IP forwarding on (containers need it)"
  _s=(); for kv in "${SYSCTLS[@]}"; do [[ ${kv// /} == net.ipv4.ip_forward=* || ${kv// /} == net.ipv6.conf.all.forwarding=* ]] || _s+=("$kv"); done; SYSCTLS=("${_s[@]}")
fi

# Write to the canonical file (grep-friendly) AND a high-precedence drop-in,
# and comment out any conflicting value already set in an editable sysctl dir.
{ echo "# CyberPatriot kernel/network hardening — overrides earlier files"; } >"$CPSYSCTL"
for kv in "${SYSCTLS[@]}"; do
  kv=${kv%%#*}; kv=${kv// /}; [[ -z $kv ]] && continue
  k=${kv%%=*}; v=${kv#*=}; kre=${k//./\\.}
  if ${DOCKER_NEEDED:-false} && [[ $k == net.ipv4.ip_forward || $k == net.ipv6.conf.all.forwarding ]]; then info "Leaving $k alone (Docker is required and needs it)"; continue; fi
  set_conf /etc/sysctl.conf "$k" "$v" "="
  echo "$k=$v" >>"$CPSYSCTL"
  for f in /etc/sysctl.d/*.conf /run/sysctl.d/*.conf /usr/local/lib/sysctl.d/*.conf; do
    [[ -f $f && $f != "$CPSYSCTL" && ! -L $f ]] || continue
    if grep -qE "^[[:space:]]*${kre}[[:space:]]*=" "$f" && ! grep -qE "^[[:space:]]*${kre}[[:space:]]*=[[:space:]]*${v}[[:space:]]*$" "$f"; then
      sed -i -E "s|^([[:space:]]*${kre}[[:space:]]*=.*)$|# \1   # overridden by CP script|" "$f"
      info "Commented out conflicting $k in $f"
    fi
  done
done
# perf_event_paranoid: at least 2 (Ubuntu ships 4 — never LOWER it)
pep=$(sysctl -n kernel.perf_event_paranoid 2>/dev/null)
[[ $pep =~ ^-?[0-9]+$ ]] && (( pep < 2 )) && echo "kernel.perf_event_paranoid = 2" >>"$CPSYSCTL"
chmod 644 "$CPSYSCTL"
run sysctl --system
# "all"/"default" don't cover interfaces that already exist for every key (send_redirects is OR'ed
# per interface) — switch them off on each live interface too
for d in /proc/sys/net/ipv4/conf/*/; do
  i=${d%/}; i=${i##*/}; [[ $i == all || $i == default ]] && continue
  for k in send_redirects accept_redirects secure_redirects accept_source_route; do [[ -w $d$k ]] && echo 0 >"$d$k" 2>/dev/null; done
  $DOCKER_NEEDED || { [[ -w ${d}forwarding ]] && [[ $i != docker* && $i != br-* ]] && echo 0 >"${d}forwarding" 2>/dev/null; }
done
for d in /proc/sys/net/ipv6/conf/*/; do
  i=${d%/}; i=${i##*/}; [[ $i == all || $i == default ]] && continue
  for k in accept_redirects accept_source_route; do [[ -w $d$k ]] && echo 0 >"$d$k" 2>/dev/null; done
done
run sysctl -p /etc/sysctl.conf

# VERIFY every value actually took effect. This catches an override from ANY source
# (e.g. /usr/lib/sysctl.d or an attacker drop-in). Anything that won't stick is
# forced with -w and, if still wrong, reported along with the overriding file.
MISS=0; CHECKED=0
for kv in "${SYSCTLS[@]}"; do
  kv=${kv%%#*}; kv=${kv// /}; [[ -z $kv ]] && continue
  k=${kv%%=*}; v=${kv#*=}
  cur=$(sysctl -n "$k" 2>/dev/null) || continue      # key absent (e.g. ipv6 off) — skip
  ((CHECKED++)); cur=${cur//[[:space:]]/}
  if [[ $cur != "$v" ]]; then
    sysctl -w "$k=$v" >/dev/null 2>&1
    cur=$(sysctl -n "$k" 2>/dev/null); cur=${cur//[[:space:]]/}
    if [[ $cur != "$v" ]]; then
      ((MISS++)); warn "sysctl $k is '$cur' but should be '$v'"
      src=$(grep -rlsE "^[[:space:]]*${k//./\\.}[[:space:]]*=" /etc/sysctl.conf /etc/sysctl.d /run/sysctl.d /usr/lib/sysctl.d /usr/local/lib/sysctl.d 2>/dev/null | grep -vxF "$CPSYSCTL" | tr '\n' ' ')
      [[ -n $src ]] && review "[!] sysctl $k overridden by: $src"
    fi
  fi
done
if ((MISS==0)); then log "sysctl: all $CHECKED applicable keys verified live (ASLR, rp_filter, syncookies, no redirects/forwarding, kptr/dmesg restricted, etc.)"
else warn "$MISS sysctl value(s) could not be enforced — see REVIEW-ME.txt (a reboot may also be required)."; fi

{ echo "--- Effective sysctl hardening values (verify against CIS / the README) ---"
  for kv in "${SYSCTLS[@]}"; do kv=${kv%%#*}; kv=${kv// /}; [[ -z $kv ]] && continue
    k=${kv%%=*}; printf '   %-45s = %s\n' "$k" "$(sysctl -n "$k" 2>/dev/null || echo '(n/a)')"; done
  echo; } >>"$REPORT"

mkdir -p /etc/security/limits.d
printf '* hard core 0\n* soft core 0\nroot hard core 0\n' >/etc/security/limits.d/99-cp-nocore.conf
log "Core dumps disabled (sysctl + limits.conf)"

#-------------------------------- SERVICES ------------------------------------
section "Services"
# Unmask README-critical services first, so the restart checks below test the CONFIG
# (a masked service can't restart, and that would wrongly roll back the hardening).
for g in "${CRIT_GROUPS[@]}"; do for u in ${g#*|}; do
  [[ $(systemctl is-enabled "$u" 2>/dev/null) == masked* ]] && { run systemctl unmask "$u"; log "Unmasked critical service $u (it had been masked)"; }
done; done

# ---- SSH ----
if $NEED_SSH; then
  is_installed openssh-server || apt_install openssh-server
  if [[ -f /etc/ssh/sshd_config ]]; then
    mkdir -p /run/sshd
    ssh-keygen -A >>"$LOG" 2>&1      # missing host keys make 'sshd -t' fail (and would undo the hardening)
    sshd -t >>"$LOG" 2>&1 || warn "sshd_config was ALREADY broken before the script: $(sshd -t 2>&1 | head -1)"
    snap=$(snapshot /etc/ssh/sshd_config /etc/ssh/sshd_config.d); backup_file /etc/ssh/sshd_config /etc/ssh/sshd_config.d
    for kv in "PermitRootLogin no" "PermitEmptyPasswords no" "PasswordAuthentication yes" "X11Forwarding no" "MaxAuthTries 3" \
              "LoginGraceTime 60" "IgnoreRhosts yes" "HostbasedAuthentication no" "PermitUserEnvironment no" \
              "ClientAliveInterval 300" "ClientAliveCountMax 3" "LogLevel VERBOSE" "UsePAM yes" "StrictModes yes" \
              "AllowAgentForwarding no" "AllowTcpForwarding no" "PubkeyAuthentication yes" "Banner /etc/issue.net"; do
      k=${kv%% *}; v=${kv#* }
      sshd_set /etc/ssh/sshd_config "$k" "$v"
      # Debian's sshd_config starts with "Include sshd_config.d/*.conf" and the FIRST value wins,
      # so a planted drop-in would override the main file — fix existing keys there too.
      for d in /etc/ssh/sshd_config.d/*.conf; do [[ -f $d ]] && sshd_set "$d" "$k" "$v" 1; done
    done
    chown root:root /etc/ssh/sshd_config; chmod 600 /etc/ssh/sshd_config
    chmod 600 /etc/ssh/ssh_host_*_key 2>/dev/null; chmod 644 /etc/ssh/ssh_host_*_key.pub 2>/dev/null
    if sshd -t >>"$LOG" 2>&1; then
      # "Protocol 2" / "UsePrivilegeSeparation yes" are on most checklists but are obsolete in
      # OpenSSH 9 — add each one only if sshd still accepts the file with it.
      for kv in "Protocol 2" "UsePrivilegeSeparation yes"; do
        cp -a /etc/ssh/sshd_config /etc/ssh/sshd_config.cptest
        sshd_set /etc/ssh/sshd_config.cptest "${kv%% *}" "${kv#* }"
        sshd -t -f /etc/ssh/sshd_config.cptest >>"$LOG" 2>&1 && cat /etc/ssh/sshd_config.cptest >/etc/ssh/sshd_config
        rm -f /etc/ssh/sshd_config.cptest
      done
      if systemctl is-enabled ssh.socket >/dev/null 2>&1; then run systemctl restart ssh.socket; run systemctl try-restart ssh.service
      else run systemctl enable ssh; run systemctl restart ssh || run systemctl restart sshd; fi
      sleep 1
      if systemctl is-active --quiet ssh || systemctl is-active --quiet ssh.socket || systemctl is-active --quiet sshd; then
        log "SSH hardened: root login off, empty passwords off, X11 off, max 3 tries (password logins still allowed)"
      else warn "SSH is not running after restart — check 'systemctl status ssh'"; fi
    else
      restore_snapshot "$snap"; warn "New sshd_config failed 'sshd -t' — rolled back. Harden SSH by hand."
    fi
    rm -rf "$snap"
  fi
else
  svc_disable ssh sshd ssh.socket
  safe_purge openssh-server
fi

# ---- FTP ----
if $NEED_FTP; then
  if is_installed vsftpd && [[ -f /etc/vsftpd.conf ]]; then
    F=/etc/vsftpd.conf; snap=$(snapshot "$F"); backup_file "$F"
    for kv in anonymous_enable=NO anon_upload_enable=NO anon_mkdir_write_enable=NO anon_other_write_enable=NO \
              local_enable=YES write_enable=YES chroot_local_user=YES allow_writeable_chroot=YES xferlog_enable=YES \
              hide_ids=YES ls_recurse_enable=NO; do
      set_conf "$F" "${kv%%=*}" "${kv#*=}" "="
    done
    chmod 600 "$F"
    if svc_restart_ok vsftpd; then
      log "vsftpd: anonymous access off, users chrooted"
      rm -rf "$snap"; snap=$(snapshot "$F")
      if [[ -f /etc/ssl/certs/ssl-cert-snakeoil.pem && -f /etc/ssl/private/ssl-cert-snakeoil.key ]]; then
        grep -qE '^rsa_cert_file=' "$F" || set_conf "$F" rsa_cert_file /etc/ssl/certs/ssl-cert-snakeoil.pem "="
        grep -qE '^rsa_private_key_file=' "$F" || set_conf "$F" rsa_private_key_file /etc/ssl/private/ssl-cert-snakeoil.key "="
        set_conf "$F" ssl_enable YES "="
        # offer TLS without REQUIRING it — forced TLS breaks plain FTP logins the README may rely on
        set_conf "$F" force_local_logins_ssl NO "="; set_conf "$F" force_local_data_ssl NO "="
        if svc_restart_ok vsftpd; then log "vsftpd: SSL/TLS enabled (optional for clients)"
          review "vsftpd: TLS is available but not forced. If the README wants encrypted FTP only, set force_local_logins_ssl=YES and force_local_data_ssl=YES in /etc/vsftpd.conf"
        else restore_snapshot "$snap"; svc_restart_ok vsftpd; warn "vsftpd would not start with SSL — SSL left off"; fi
      fi
    else
      restore_snapshot "$snap"; svc_restart_ok vsftpd; warn "vsftpd failed to restart with new config — rolled back"
    fi
    rm -rf "$snap"
  fi
  if is_installed pure-ftpd || is_installed pure-ftpd-common; then
    mkdir -p /etc/pure-ftpd/conf; echo yes >/etc/pure-ftpd/conf/NoAnonymous; echo yes >/etc/pure-ftpd/conf/ChrootEveryone
    svc_restart_ok pure-ftpd && log "pure-ftpd: anonymous off, chroot on" || warn "pure-ftpd not running — check it"
  fi
  { is_installed proftpd-basic || is_installed proftpd-core; } && \
    review "[!] proftpd installed: remove/disable any <Anonymous> block in /etc/proftpd/proftpd.conf and set 'RootLogin off'"
else
  svc_disable vsftpd pure-ftpd proftpd tftpd-hpa
  for p in vsftpd pure-ftpd pure-ftpd-common proftpd-basic proftpd-core ftpd inetutils-ftpd tftpd-hpa tftpd atftpd; do safe_purge "$p"; done
fi

# ---- Samba ----
if $NEED_SAMBA; then
  if [[ -f /etc/samba/smb.conf ]]; then
    F=/etc/samba/smb.conf; snap=$(snapshot "$F"); backup_file "$F"
    ini_set "$F" global "server min protocol" SMB2 " = "
    if ! $SAMBA_GUEST; then
      ini_set "$F" global "restrict anonymous" 2 " = "
      ini_set "$F" global "usershare allow guests" no " = "
      ini_set "$F" global "map to guest" never " = "
      sed -i -E 's/^([[:space:]]*(guest ok|public)[[:space:]]*=[[:space:]]*)(yes|true|1)[[:space:]]*$/\1no/I' "$F"
    fi
    if testparm -s "$F" >/dev/null 2>&1; then
      svc_restart_ok smbd && log "Samba hardened (no anonymous/guest, SMB1 off)" || warn "smbd not running after restart"
      unit_exists nmbd && run systemctl restart nmbd
    else restore_snapshot "$snap"; warn "smb.conf failed testparm — rolled back"; fi
    rm -rf "$snap"
    if command -v pdbedit >/dev/null; then
      for su in $(pdbedit -L 2>/dev/null | cut -d: -f1); do
        if in_list "$su" "${AUTH_ALL[@]}"; then
          [[ $su == "$MAIN_USER" && $CHANGE_MAIN_PW != true ]] && continue   # keep YOUR Samba password as-is
          (echo "$PW"; echo "$PW") | smbpasswd -s "$su" >>"$LOG" 2>&1 && info "Samba password updated for $su"
        else smbpasswd -x "$su" >>"$LOG" 2>&1 && log "Removed unauthorized Samba user $su"; fi
      done
    fi
    { echo "--- Samba shares (check paths/permissions against README) ---"; testparm -s 2>/dev/null | grep -E '^\[|path|guest|writ|read only'; echo; } >>"$REPORT"
  fi
else
  svc_disable smbd nmbd samba samba-ad-dc
  safe_purge samba
fi

# ---- Web ----
if $NEED_WEB; then
  if is_installed apache2; then
    snap=$(snapshot /etc/apache2 /etc/php); backup_file /etc/apache2
    SEC=/etc/apache2/conf-available/security.conf
    if [[ -f $SEC ]]; then
      set_conf "$SEC" ServerTokens Prod " "; set_conf "$SEC" ServerSignature Off " "; set_conf "$SEC" TraceEnable Off " "
      run a2enconf security
    fi
    for f in /etc/apache2/apache2.conf /etc/apache2/sites-available/*.conf; do
      [[ -f $f ]] && sed -i -E '/^[[:space:]]*Options[[:space:]]/{s/\+Indexes/-Indexes/g; s/([[:space:]])Indexes([[:space:]]|$)/\1\2/g; s/^([[:space:]]*Options)[[:space:]]*$/\1 None/}' "$f"
    done
    for ini in /etc/php/*/apache2/php.ini /etc/php/*/fpm/php.ini /etc/php/*/cgi/php.ini; do
      [[ -f $ini ]] || continue
      set_conf "$ini" expose_php Off; set_conf "$ini" display_errors Off; set_conf "$ini" allow_url_include Off; set_conf "$ini" log_errors On
    done
    if apache2ctl configtest >>"$LOG" 2>&1 && svc_restart_ok apache2; then
      log "Apache: ServerTokens Prod, ServerSignature Off, TRACE off, directory listing off; PHP expose_php/display_errors off"
    else
      # only wipe /etc/apache2 if the snapshot really holds a copy of it
      if [[ -d $snap/etc/apache2 ]]; then rm -rf /etc/apache2; restore_snapshot "$snap"; fi
      svc_restart_ok apache2; warn "Apache config failed test — rolled back"
    fi
    rm -rf "$snap"
  fi
  if is_installed nginx-common || is_installed nginx; then
    NG=/etc/nginx/nginx.conf; snap=$(snapshot "$NG"); backup_file "$NG"
    if grep -qE '^[[:space:]]*#?[[:space:]]*server_tokens' "$NG"; then
      sed -i -E 's/^([[:space:]]*)#?[[:space:]]*server_tokens[[:space:]]+[a-z]+;/\1server_tokens off;/' "$NG"
    else sed -i -E '0,/^[[:space:]]*http[[:space:]]*\{/s//&\n\tserver_tokens off;/' "$NG"; fi
    if nginx -t >>"$LOG" 2>&1; then run systemctl reload nginx; log "Nginx: server_tokens off"
    else restore_snapshot "$snap"; warn "nginx config test failed — rolled back"; fi
    rm -rf "$snap"
  fi
  { echo "--- PHP files in web roots (look for web shells: eval, base64_decode, system, shell_exec) ---"
    grep -rlsE 'eval\(|base64_decode\(|shell_exec\(|system\(|passthru\(|exec\(' /var/www /srv 2>/dev/null --include='*.php' | head -50; echo; } >>"$REPORT"
else
  svc_disable apache2 nginx lighttpd
  for p in apache2 apache2-bin nginx nginx-core nginx-full nginx-light nginx-extras nginx-common lighttpd; do safe_purge "$p"; done
fi

# ---- MariaDB / MySQL (Debian 12's "mysql" is MariaDB) ----
if $NEED_MYSQL; then
  # bind-address / bind_address, local-infile / local_infile can sit in any server section of any
  # option file. Comment them out everywhere (plus skip-grant-tables = no passwords at all), then
  # set them once in the main server file.
  cnf=""; for c in /etc/mysql/mysql.conf.d/mysqld.cnf /etc/mysql/mariadb.conf.d/50-server.cnf; do [[ -f $c ]] && { cnf=$c; break; }; done
  if [[ -n $cnf ]]; then
    snap=$(snapshot /etc/mysql); backup_file /etc/mysql
    MYRE='^[[:space:]]*(bind[-_]address|local[-_]infile|skip[-_]grant[-_]tables)([[:space:]]*=.*)?[[:space:]]*$'
    for f in /etc/mysql/my.cnf /etc/mysql/mysql.cnf /etc/mysql/mariadb.cnf /etc/mysql/conf.d/*.cnf /etc/mysql/mariadb.conf.d/*.cnf /etc/mysql/mysql.conf.d/*.cnf; do
      [[ -f $f && ! -L $f ]] || continue
      if grep -qiE "$MYRE" "$f"; then
        grep -iE '^[[:space:]]*skip[-_]grant[-_]tables' "$f" >/dev/null && warn "skip-grant-tables was set in $f (database had NO password checks) — removed"
        sed -i -E "s/$MYRE/# & # replaced by CP script/I" "$f"
      fi
    done
    $DB_REMOTE || ini_set "$cnf" mysqld bind-address 127.0.0.1 " = "
    ini_set "$cnf" mysqld local-infile 0 " = "
    svcn=mysql; unit_exists mariadb && ! unit_exists mysql && svcn=mariadb
    if svc_restart_ok "$svcn"; then log "MariaDB/MySQL: local-only bind (unless remote needed), LOCAL INFILE off, no skip-grant-tables ($cnf + drop-ins)"
    else [[ -d $snap/etc/mysql ]] && { rm -rf /etc/mysql; restore_snapshot "$snap"; }; svc_restart_ok "$svcn"; warn "Database failed to restart — rolled back /etc/mysql"; fi
    rm -rf "$snap"
  fi
  review "[!] MariaDB/MySQL accounts are checked in 'Service backdoors & config audit' below."
else
  svc_disable mariadb mysql
  for p in $(installed_matching 'default-mysql-server' 'mariadb-server*' 'mysql-server*'); do safe_purge "$p"; done
fi

# ---- PostgreSQL ----
if $NEED_PGSQL; then
  for pc in /etc/postgresql/*/main/postgresql.conf; do
    [[ -f $pc ]] || continue
    snap=$(snapshot "$pc"); backup_file "$pc"
    $DB_REMOTE || set_conf "$pc" listen_addresses "'localhost'"
    if svc_restart_ok postgresql; then log "PostgreSQL: listens on localhost only ($pc)"
    else restore_snapshot "$snap"; svc_restart_ok postgresql; warn "PostgreSQL failed restart — rolled back"; fi
    rm -rf "$snap"
  done
  { echo "--- PostgreSQL 'trust' auth lines (no password needed — change to scram-sha-256 if safe) ---"
    grep -HnE '^[^#]*[[:space:]]trust([[:space:]]|$)' /etc/postgresql/*/main/pg_hba.conf 2>/dev/null; echo; } >>"$REPORT"
else
  svc_disable postgresql
  for p in $(installed_matching 'postgresql' 'postgresql-[0-9]*'); do safe_purge "$p"; done
fi

# ---- DNS ----
if $NEED_DNS; then
  O=/etc/bind/named.conf.options
  if [[ -f $O ]]; then
    snap=$(snapshot "$O"); backup_file "$O"
    grep -qE '^[[:space:]]*version[[:space:]]' "$O" || sed -i -E '0,/^[[:space:]]*options[[:space:]]*\{/s//&\n\tversion "not disclosed";/' "$O"
    grep -qE '^[[:space:]]*allow-transfer' "$O" || sed -i -E '0,/^[[:space:]]*options[[:space:]]*\{/s//&\n\tallow-transfer { none; };/' "$O"
    if named-checkconf >>"$LOG" 2>&1; then
      { svc_restart_ok named || svc_restart_ok bind9; } && log "BIND: version hidden, zone transfers blocked"
    else restore_snapshot "$snap"; warn "named-checkconf failed — rolled back"; fi
    rm -rf "$snap"
  fi
else
  svc_disable named bind9
  safe_purge bind9
fi

# ---- Mail (Debian installs Exim by default) ----
purge_mail_servers() {
  svc_disable postfix dovecot exim4 sendmail
  local p
  for p in postfix dovecot-core dovecot-imapd dovecot-pop3d exim4 exim4-daemon-light exim4-daemon-heavy exim4-base exim4-config sendmail sendmail-bin; do safe_purge "$p"; done
}
if $NEED_MAIL; then
  if command -v postconf >/dev/null; then
    backup_file /etc/postfix/main.cf
    postconf -e 'disable_vrfy_command = yes' 'smtpd_banner = $myhostname ESMTP' >>"$LOG" 2>&1
    postfix check >>"$LOG" 2>&1 && svc_restart_ok postfix && log "Postfix: VRFY disabled, banner hides version"
  fi
  if is_installed exim4-base; then
    review "[!] Exim is the mail server: check dc_local_interfaces in /etc/exim4/update-exim4.conf.conf ('127.0.0.1 ; ::1' = local only) matches what the README needs."
  fi
else
  purge_mail_servers
fi

# ---- Printing ----
if ! $NEED_PRINT; then svc_disable cups cups.socket cups.path cups-browsed; fi

# ---- NFS ----
if $NEED_NFS; then
  if [[ -f /etc/exports ]] && grep -q no_root_squash /etc/exports; then
    backup_file /etc/exports; sed -i 's/no_root_squash/root_squash/g' /etc/exports; run exportfs -ra
    log "NFS: no_root_squash -> root_squash"
  fi
else
  svc_disable nfs-server nfs-kernel-server rpcbind rpcbind.socket
  safe_purge nfs-kernel-server; safe_purge rpcbind
fi

# ---- Network printer/device discovery (not needed without printing) ----
$NEED_PRINT || svc_disable avahi-daemon.socket avahi-daemon

# ---- Other servers you answered about up front ----
for e in "${SERVER_REMOVE[@]}"; do
  IFS='|' read -r pkg unit desc <<<"$e"
  svc_disable "$unit"
  [[ $desc == *"(service only)"* ]] || safe_purge "$pkg"
done
for e in "${SERVER_KEEP[@]}"; do IFS='|' read -r pkg unit desc <<<"$e"; review "Kept (README-required): $desc ($pkg) — check its config by hand."; done

# ---- README-critical services must be ENABLED and RUNNING (attackers like to stop/mask them) ----
section "Critical services: enabled & running"
ensure_running() { # NAME UNIT... — prefers whichever unit is already enabled
  local name=$1 u pick=""; shift
  for u in "$@"; do unit_exists "$u" && systemctl is-enabled --quiet "$u" 2>/dev/null && { pick=$u; break; }; done
  if [[ -z $pick ]]; then for u in "$@"; do unit_exists "$u" && { pick=$u; break; }; done; fi
  if [[ -z $pick ]]; then warn "README needs $name, but none of these is installed: $* — install it!"; return 1; fi
  systemctl unmask "$pick" >>"$LOG" 2>&1
  systemctl enable "$pick" >>"$LOG" 2>&1      # (static units can't be "enabled" — that's fine)
  systemctl start "$pick" >>"$LOG" 2>&1
  if systemctl is-active --quiet "$pick"; then log "Critical service $name ($pick) is enabled and running"
  else warn "Critical service $name ($pick) would not start — check: systemctl status $pick"; fi
}
for g in "${CRIT_GROUPS[@]}"; do read -ra us <<<"${g#*|}"; ensure_running "${g%%|*}" "${us[@]}"; done
$NEED_SAMBA && unit_exists nmbd && ensure_running "Samba NetBIOS" nmbd
$NEED_MAIL && unit_exists dovecot && ensure_running "Dovecot" dovecot
((${#CRIT_GROUPS[@]})) || info "No critical services were listed."

#----------------------- SERVICE BACKDOORS & CONFIG AUDIT ---------------------
section "Service backdoors & config audit (SSH, Samba, databases, web, FTP, mail, NFS)"
# ---- SSH: things sshd_set deliberately doesn't touch ----
if $NEED_SSH && [[ -f /etc/ssh/sshd_config ]] && command -v sshd >/dev/null; then
  mkdir -p /run/sshd
  SSHF=(/etc/ssh/sshd_config); for f in /etc/ssh/sshd_config.d/*.conf; do [[ -f $f ]] && SSHF+=("$f"); done
  snap=$(snapshot /etc/ssh/sshd_config /etc/ssh/sshd_config.d); SSHCH=0
  # Include lines pointing somewhere other than sshd_config.d
  while IFS= read -r l; do
    warn "sshd loads extra config from outside sshd_config.d: $l"; review "[!] sshd Include: $l"
  done < <(grep -HnE '^[[:space:]]*Include[[:space:]]' "${SSHF[@]}" 2>/dev/null | grep -vE 'Include[[:space:]]+(/etc/ssh/)?sshd_config\.d/\*\.conf[[:space:]]*$')
  # Match blocks that switch dangerous things back on
  while IFS=$'\t' read -r f n hdr what; do
    warn "sshd Match block in $f (line $n: $hdr) sets: $what"
    if ask_yn "   Comment out that whole Match block? (yes unless the README needs it)"; then
      awk -v s="$n" 'FNR==s{on=1} on && FNR>s && tolower($1)=="match"{on=0} on && $0 !~ /^[[:space:]]*#/ {print "# " $0 "   # disabled by CP script"; next} {print}' "$f" >"$f.cptmp" && cat "$f.cptmp" >"$f"; rm -f "$f.cptmp"
      ((SSHCH++))
    fi
  done < <(awk -v OFS='\t' '
      FNR==1 { if (m != "" && w != "") print pf, mn, m, w; m = ""; w = "" }
      { k = tolower($1) }
      k == "match" { if (m != "" && w != "") print FILENAME, mn, m, w; m = $0; mn = FNR; w = ""; pf = FILENAME; next }
      m != "" && $0 !~ /^[[:space:]]*#/ && (k == "permitrootlogin" && tolower($2) != "no" || k == "permitemptypasswords" && tolower($2) == "yes" \
          || k ~ /^(authorizedkeysfile|authorizedkeyscommand|authorizedprincipalsfile|authorizedprincipalscommand|forcecommand)$/ \
          || (k ~ /^(permittunnel|gatewayports|permituserenvironment|x11forwarding|allowtcpforwarding)$/ && tolower($2) != "no")) { w = w (w == "" ? "" : "; ") $1 " " $2 }
      END { if (m != "" && w != "") print pf, mn, m, w }' "${SSHF[@]}")
  # Global key/command redirection
  akc=$(sshd -T 2>/dev/null | awk '$1=="authorizedkeyscommand"{print $2; exit}')
  if [[ -n $akc && $akc != none ]]; then
    warn "sshd runs '$akc' to look up login keys (AuthorizedKeysCommand) — a program can let anyone in"
    ask_yn "   Turn AuthorizedKeysCommand off?" && { sshd_set /etc/ssh/sshd_config AuthorizedKeysCommand none; for d in "${SSHF[@]:1}"; do sshd_set "$d" AuthorizedKeysCommand none 1; done; ((SSHCH++)); }
  fi
  akf=$(sshd -T 2>/dev/null | awk '$1=="authorizedkeysfile"{ $1=""; sub(/^ /,""); print; exit}')
  if [[ -n $akf && $akf != ".ssh/authorized_keys .ssh/authorized_keys2" && $akf != ".ssh/authorized_keys" ]]; then
    warn "sshd reads login keys from a non-standard place: AuthorizedKeysFile $akf"
    ask_yn "   Set it back to .ssh/authorized_keys?" && { sshd_set /etc/ssh/sshd_config AuthorizedKeysFile ".ssh/authorized_keys .ssh/authorized_keys2"; for d in "${SSHF[@]:1}"; do sshd_set "$d" AuthorizedKeysFile ".ssh/authorized_keys .ssh/authorized_keys2" 1; done; ((SSHCH++)); }
  fi
  sp=$(sshd -T 2>/dev/null | awk '$1=="port"{print $2}' | sort -u | tr '\n' ' ')
  [[ -n ${sp// /} && ${sp// /} != 22 ]] && { warn "SSH listens on port(s) $sp(not 22) — make sure the README expects that"; review "SSH port(s): $sp"; }
  mapfile -t SSH_AU < <(sshd -T 2>/dev/null | awk '$1=="allowusers"{for(i=2;i<=NF;i++) print $i}' | sed 's/@.*//' | sort -u)
  mapfile -t SSH_DU < <(sshd -T 2>/dev/null | awk '$1=="denyusers"{for(i=2;i<=NF;i++) print $i}' | sed 's/@.*//' | sort -u)
  if ((${#SSH_AU[@]})); then
    for u in "${AUTH_ALL[@]}"; do in_list "$u" "${SSH_AU[@]}" || warn "sshd AllowUsers does NOT include authorized user '$u' (they can't SSH in)"; done
    for u in "${SSH_AU[@]}"; do [[ $u == *[*?]* ]] && continue; in_list "$u" "${AUTH_ALL[@]}" || warn "sshd AllowUsers lets in '$u', who is NOT an authorized user"; done
  fi
  for u in "${SSH_DU[@]}"; do in_list "$u" "${AUTH_ALL[@]}" && warn "sshd DenyUsers blocks authorized user '$u'"; done
  fc=$(sshd -T 2>/dev/null | awk '$1=="forcecommand"{ $1=""; print; exit}')
  [[ -n ${fc// /} && ${fc// /} != none ]] && warn "sshd ForceCommand is set globally:$fc — check it in /etc/ssh/sshd_config"
  # Modern crypto + extra limits — each added only if this sshd accepts it
  for kv in "Ciphers chacha20-poly1305@openssh.com,aes256-gcm@openssh.com,aes128-gcm@openssh.com,aes256-ctr,aes192-ctr,aes128-ctr" \
            "MACs hmac-sha2-512-etm@openssh.com,hmac-sha2-256-etm@openssh.com,umac-128-etm@openssh.com,hmac-sha2-512,hmac-sha2-256" \
            "KexAlgorithms curve25519-sha256,curve25519-sha256@libssh.org,diffie-hellman-group16-sha512,diffie-hellman-group18-sha512,diffie-hellman-group-exchange-sha256" \
            "PermitTunnel no" "GatewayPorts no" "AllowStreamLocalForwarding no" "Compression no" "MaxSessions 4" "MaxStartups 10:30:60" "DebianBanner no"; do
    cp -a /etc/ssh/sshd_config /etc/ssh/sshd_config.cptest
    sshd_set /etc/ssh/sshd_config.cptest "${kv%% *}" "${kv#* }"
    if sshd -t -f /etc/ssh/sshd_config.cptest >>"$LOG" 2>&1; then
      cat /etc/ssh/sshd_config.cptest >/etc/ssh/sshd_config; for d in "${SSHF[@]:1}"; do sshd_set "$d" "${kv%% *}" "${kv#* }" 1; done; ((SSHCH++))
    fi
    rm -f /etc/ssh/sshd_config.cptest
  done
  if ((SSHCH)); then
    if sshd -t >>"$LOG" 2>&1; then
      run systemctl try-restart ssh.service; run systemctl try-restart sshd.service
      log "SSH: strong ciphers/MACs/key exchange, no tunnels/gateway ports, risky Match blocks & key redirects handled"
    else restore_snapshot "$snap"; warn "sshd -t failed after the extra SSH changes — rolled them back"; fi
  fi
  rm -rf "$snap"
fi

# ---- fail2ban: block repeated wrong SSH passwords ----
if $NEED_SSH && [[ ${APT_OK:-true} == true ]]; then
  if is_installed fail2ban || ask_yn "Install fail2ban (temporarily bans computers that keep guessing SSH passwords)?"; then
    is_installed fail2ban || apt_install fail2ban python3-systemd
    if [[ -d /etc/fail2ban ]]; then
      mkdir -p /etc/fail2ban/jail.d
      printf '[sshd]\nenabled = true\nbackend = systemd\nmaxretry = 5\nfindtime = 10m\nbantime = 10m\nignoreip = 127.0.0.1/8 ::1\n' >/etc/fail2ban/jail.d/cp-sshd.local
      if fail2ban-client -t >>"$LOG" 2>&1 && { systemctl enable fail2ban >>"$LOG" 2>&1; svc_restart_ok fail2ban; }; then
        log "fail2ban: SSH jail on (5 wrong passwords in 10 min = 10 min ban)"
      else rm -f /etc/fail2ban/jail.d/cp-sshd.local; svc_restart_ok fail2ban; warn "fail2ban didn't accept the SSH jail — removed it (check: fail2ban-client -t)"; fi
    fi
  fi
fi

# ---- Samba: share options that run commands or act as root ----
if $NEED_SAMBA && [[ -f /etc/samba/smb.conf ]]; then
  F=/etc/samba/smb.conf; snap=$(snapshot /etc/samba); backup_file "$F"; SMBCH=0
  SMB_BAD='^[[:space:]]*((root[[:space:]]+)?(pre|post)[[:space:]]*exec|magic (script|output)|(add|delete|rename) (user|group|machine|user to group) script|message command|panic action|force (user|group)[[:space:]]*=[[:space:]]*root|admin users|wide links[[:space:]]*=[[:space:]]*(yes|true|1)|allow insecure wide links|guest only[[:space:]]*=[[:space:]]*(yes|true|1)|usershare allow guests[[:space:]]*=[[:space:]]*(yes|true|1)|create mask[[:space:]]*=[[:space:]]*0?7?77|directory mask[[:space:]]*=[[:space:]]*0?7?77)'
  $SAMBA_GUEST && SMB_BAD=${SMB_BAD//|guest only[[:space:]]*=[[:space:]]*(yes|true|1)|usershare allow guests[[:space:]]*=[[:space:]]*(yes|true|1)/}
  while IFS=: read -r n line; do
    warn "smb.conf line $n: $line"
    if ask_yn "   Comment it out? (it runs commands / acts as root / exposes files — yes unless the README needs it)"; then
      sed -i "${n}s/^/# disabled by CP script: /" "$F"; ((SMBCH++)); fi
  done < <(grep -inE "$SMB_BAD" "$F")
  SMB_SET=("server signing|mandatory" "smb encrypt|desired" "ntlm auth|ntlmv2-only")
  $SAMBA_GUEST || SMB_SET+=("restrict anonymous|2" "map to guest|never" "usershare allow guests|no")
  for kv in "${SMB_SET[@]}"; do
    ini_set "$F" global "${kv%%|*}" "${kv#*|}" " = "
  done
  if testparm -s "$F" >/dev/null 2>&1; then
    svc_restart_ok smbd && log "Samba: signing required, encryption preferred, NTLMv2 only, no guest mapping${SMBCH:+, $SMBCH risky line(s) disabled}" || warn "smbd not running after restart"
  else restore_snapshot "$snap"; warn "smb.conf failed testparm after the audit changes — rolled back"; fi
  rm -rf "$snap"
  { echo "--- Samba shares (path / writable / guest) ---"; testparm -s 2>/dev/null | grep -E '^\[|path|writ|read only|guest|valid users' | sed 's/^/   /'; echo; } >>"$REPORT"
fi

# ---- MariaDB / MySQL accounts ----
if $NEED_MYSQL && command -v mysql >/dev/null 2>&1; then
  MQ=(mysql --protocol=socket -uroot -NB)
  if dbu=$("${MQ[@]}" -e "SELECT user, host, plugin, IF(authentication_string='' AND plugin NOT IN ('unix_socket','auth_socket'),'NO-PASSWORD','') FROM mysql.user" 2>>"$LOG"); then
    { echo "--- Database accounts (user / host / auth plugin) ---"; sed 's/^/   /' <<<"$dbu"; echo; } >>"$REPORT"
    while IFS=$'\t' read -r du dh dp dn; do
      if [[ -z $du ]]; then
        warn "Database has an ANONYMOUS account (''@'$dh')"
        ask_yn "   Drop it?" && "${MQ[@]}" -e "DROP USER ''@'$dh'" 2>>"$LOG" && log "Dropped anonymous DB account @$dh"
      elif [[ $du == root && $dh != localhost && $dh != 127.0.0.1 && $dh != ::1 ]]; then
        warn "Database root can log in from '$dh' (remote root)"
        ask_yn "   Drop root@'$dh'?" && "${MQ[@]}" -e "DROP USER 'root'@'$dh'" 2>>"$LOG" && log "Dropped remote DB root@$dh"
      elif [[ $dn == NO-PASSWORD ]]; then
        warn "Database account '$du'@'$dh' has NO password — set one: ALTER USER '$du'@'$dh' IDENTIFIED BY '...';"
      fi
    done <<<"$dbu"
    sup=$("${MQ[@]}" -e "SELECT CONCAT(user,'@',host) FROM mysql.user WHERE Super_priv='Y' AND user NOT IN ('root','mysql','mariadb.sys','debian-sys-maint','mysql.session','mysql.sys')" 2>/dev/null | tr '\n' ' ')
    [[ -n ${sup// /} ]] && warn "Database accounts with SUPER (admin) rights besides root: $sup — check the README"
    if "${MQ[@]}" -e "SHOW DATABASES" 2>/dev/null | grep -qx test; then
      ask_yn "The default 'test' database exists (anyone can use it). Drop it?" && "${MQ[@]}" -e "DROP DATABASE test; DELETE FROM mysql.db WHERE Db='test' OR Db='test\\_%'" 2>>"$LOG" && log "Dropped test database"
    fi
    "${MQ[@]}" -e "FLUSH PRIVILEGES" 2>>"$LOG"
  else review "[!] Couldn't log in to the database as root through the socket — check accounts by hand (SELECT user,host,plugin FROM mysql.user;)"; fi
fi

# ---- PostgreSQL: 'trust' = no password ----
if $NEED_PGSQL; then
  for hba in /etc/postgresql/*/main/pg_hba.conf; do
    [[ -f $hba ]] || continue
    backup_file "$hba"; pgch=0
    while IFS=: read -r n line; do
      warn "pg_hba.conf: '$line' — 'trust' lets anyone connect as that database user with NO password"
      ask_yn "   Change it to scram-sha-256 (password required)?" && { sed -i -E "${n}s/[[:space:]]trust[[:space:]]*$/ scram-sha-256/" "$hba"; ((pgch++)); }
    done < <(grep -nE '^[[:space:]]*[^#].*[[:space:]]trust[[:space:]]*$' "$hba")
    grep -nE '^[[:space:]]*host.*(0\.0\.0\.0/0|::/0|[[:space:]]all[[:space:]]+all[[:space:]]+all)' "$hba" | sed "s|^|   $hba:|" >>"$REPORT"
    pc=${hba%/pg_hba.conf}/postgresql.conf
    [[ -f $pc ]] && { backup_file "$pc"; set_conf "$pc" password_encryption scram-sha-256; set_conf "$pc" log_connections on; set_conf "$pc" log_disconnections on; ((pgch++)); }
    grep -qE "^[[:space:]]*ssl[[:space:]]*=[[:space:]]*'?(on|true)" "$pc" 2>/dev/null || review "[!] PostgreSQL: ssl is not on in $pc"
    ((pgch)) && { run systemctl reload postgresql || run systemctl restart postgresql; log "PostgreSQL: scram-sha-256 passwords, connection logging ($hba)"; }
  done
fi

# ---- Redis / MongoDB (if the README kept them) ----
if is_installed redis-server && [[ -f /etc/redis/redis.conf ]]; then
  RC=/etc/redis/redis.conf; backup_file "$RC"
  set_conf "$RC" protected-mode yes " "
  b=$(awk 'tolower($1)=="bind"{ $1=""; print; exit}' "$RC")
  if [[ -z $b || $b == *0.0.0.0* || $b == *'*'* ]]; then
    warn "Redis listens on every network interface (bind${b:- not set})"
    ask_yn "   Make it local-only (bind 127.0.0.1 -::1)? (no if other computers must use it)" && set_conf "$RC" bind "127.0.0.1 -::1" " "
  fi
  grep -qE '^[[:space:]]*requirepass[[:space:]]+[^[:space:]]' "$RC" || review "[!] Redis has no password (requirepass) — set one if the README allows"
  svc_restart_ok redis-server && log "Redis: protected-mode on" || warn "redis-server didn't restart — check $RC"
fi
for mc in /etc/mongod.conf /etc/mongodb.conf; do
  [[ -f $mc ]] || continue
  grep -qE 'authorization:[[:space:]]*enabled' "$mc" || warn "MongoDB ($mc): authorization is NOT enabled (anyone can read/write)"
  grep -qE 'bindIp:[[:space:]]*(0\.0\.0\.0|::)' "$mc" && warn "MongoDB ($mc) listens on every interface (bindIp 0.0.0.0)"
done

# ---- Web: Apache modules/headers/TLS, PHP, Nginx, web roots and web shells ----
if $NEED_WEB; then
  if command -v apache2ctl >/dev/null && [[ -d /etc/apache2 ]]; then
    snap=$(snapshot /etc/apache2); APCH=0
    for m in autoindex status info userdir cgi cgid dav dav_fs dav_lock; do
      [[ -e /etc/apache2/mods-enabled/$m.load ]] || continue
      ask_yn "Apache module '$m' is enabled (directory listings / server info / user dirs / CGI / WebDAV). Disable it? (no if the site needs it)" \
        && a2dismod -f "$m" >>"$LOG" 2>&1 && { log "Apache: disabled mod_$m"; ((APCH++)); }
    done
    a2enmod headers >>"$LOG" 2>&1
    cat >/etc/apache2/conf-available/zz-cp-security.conf <<'APEOF'
# Added by CyberPatriot hardening script
<IfModule mod_headers.c>
  Header always set X-Content-Type-Options "nosniff"
  Header always set X-Frame-Options "SAMEORIGIN"
  Header always set Referrer-Policy "strict-origin-when-cross-origin"
  Header unset X-Powered-By
</IfModule>
FileETag None
<Directory /var/www/>
  Options -Indexes
</Directory>
<IfModule mod_ssl.c>
  SSLProtocol all -SSLv3 -TLSv1 -TLSv1.1
  SSLHonorCipherOrder on
</IfModule>
APEOF
    a2enconf zz-cp-security >>"$LOG" 2>&1; ((APCH++))
    if apache2ctl configtest >>"$LOG" 2>&1; then run systemctl reload apache2; log "Apache: security headers, no ETags/listings, TLS 1.2+ only"
    else a2disconf zz-cp-security >>"$LOG" 2>&1; [[ -d $snap/etc/apache2 ]] && { rm -rf /etc/apache2; restore_snapshot "$snap"; }
         run systemctl reload apache2; warn "Apache configtest failed after the audit changes — rolled back"; fi
    rm -rf "$snap"
    { echo "--- Apache sites: DocumentRoot / proxy / aliases (look for odd paths or ProxyPass backdoors) ---"
      grep -HnsE '^[[:space:]]*(DocumentRoot|ProxyPass|ProxyPassReverse|Alias|ScriptAlias|<Directory)' /etc/apache2/sites-enabled/* /etc/apache2/conf-enabled/* | sed 's/^/   /'
      echo "--- .htaccess files ---"; find /var/www /srv -xdev -name .htaccess 2>/dev/null | head -30 | sed 's/^/   /'; echo; } >>"$REPORT"
  fi
  for ini in /etc/php/*/apache2/php.ini /etc/php/*/fpm/php.ini /etc/php/*/cgi/php.ini; do
    [[ -f $ini ]] || continue
    backup_file "$ini"
    set_conf "$ini" session.cookie_httponly 1; set_conf "$ini" session.use_strict_mode 1; set_conf "$ini" session.use_only_cookies 1
    set_conf "$ini" allow_url_include Off; set_conf "$ini" enable_dl Off
    grep -qE '^[[:space:]]*disable_functions[[:space:]]*=[[:space:]]*[^[:space:]]' "$ini" || review "[!] PHP ($ini): disable_functions is empty — consider exec,passthru,shell_exec,system,proc_open,popen if the site doesn't need them"
    grep -qiE '^[[:space:]]*allow_url_fopen[[:space:]]*=[[:space:]]*(on|1)' "$ini" && review "PHP ($ini): allow_url_fopen is On — turn Off unless the web app fetches URLs"
  done
  ls /etc/php/*/apache2/php.ini >/dev/null 2>&1 && { run systemctl reload apache2; log "PHP: HttpOnly/strict session cookies, no remote includes, no dl()"; }
  for u in /etc/php/*/fpm; do [[ -d $u ]] || continue; v=${u#/etc/php/}; v=${v%/fpm}; run systemctl try-restart "php$v-fpm"; done
  if command -v nginx >/dev/null; then
    grep -rHnsE '^[[:space:]]*autoindex[[:space:]]+on' /etc/nginx/ | while IFS= read -r l; do warn "Nginx directory listing on: $l"; done
    grep -rHnsE '^[[:space:]]*ssl_protocols.*(SSLv3|TLSv1[[:space:]]|TLSv1;|TLSv1\.1)' /etc/nginx/ | while IFS= read -r l; do warn "Nginx allows old TLS: $l"; done
  fi
  # Web roots: world-writable files, and web shells (each one shown; you pick)
  WWW=(); for d in /var/www /srv/www /srv/http /usr/share/nginx/html; do [[ -d $d ]] && WWW+=("$d"); done
  if ((${#WWW[@]})); then
    n=$(find "${WWW[@]}" -xdev -perm -0002 ! -type l 2>/dev/null | wc -l)
    ((n)) && ask_yn "$n world-writable file(s)/folder(s) in the web root(s). Remove world-write?" && find "${WWW[@]}" -xdev -perm -0002 ! -type l -exec chmod o-w {} + && log "Removed world-write from $n web-root item(s)"
    mapfile -t SHELLS < <( { grep -rlsiE --include='*.php*' --include='*.phtml' --include='*.inc' \
      '(eval|assert|system|shell_exec|passthru|exec|popen|proc_open)[[:space:]]*\([[:space:]]*(base64_decode[[:space:]]*\()?[[:space:]]*\$_(GET|POST|REQUEST|COOKIE|SERVER)|preg_replace[[:space:]]*\(.*/e["'\'']|c99shell|r57shell|b374k|FilesMan|WSO [0-9]|weevely' "${WWW[@]}" 2>/dev/null
      find "${WWW[@]}" -xdev -type f \( -name '.*.php' -o -path '*/uploads/*.php' -o -path '*/upload/*.php' -o -path '*/images/*.php' \) 2>/dev/null; } | awk '!s[$0]++')
    quarantine_files "likely WEB SHELLS (PHP that runs commands from the URL, hidden .php files, PHP in upload folders)" "${SHELLS[@]}"
    { echo "--- phpinfo() pages (leak server details) ---"; grep -rlsE 'phpinfo[[:space:]]*\(' "${WWW[@]}" --include='*.php' | head -20 | sed 's/^/   /'; echo; } >>"$REPORT"
  fi
fi

# ---- FTP / mail / NFS / CUPS / BIND ----
if $NEED_FTP && [[ -f /etc/vsftpd.conf ]]; then
  backup_file /etc/vsftpd.conf
  for kv in ssl_sslv2=NO ssl_sslv3=NO ssl_tlsv1=NO; do set_conf /etc/vsftpd.conf "${kv%%=*}" "${kv#*=}" "="; done
  if svc_restart_ok vsftpd; then log "vsftpd: old SSL/TLS versions off"
  else for kv in ssl_sslv2 ssl_sslv3 ssl_tlsv1; do sed -i "/^$kv=/d" /etc/vsftpd.conf; done; svc_restart_ok vsftpd; warn "vsftpd refused the TLS options — removed them again"; fi
fi
if $NEED_FTP; then
  [[ -f /etc/ftpusers ]] || printf 'root\n' >/etc/ftpusers
  for su in root daemon bin sys nobody; do grep -qx "$su" /etc/ftpusers || echo "$su" >>/etc/ftpusers; done
  info "/etc/ftpusers blocks FTP logins for root and system accounts"
fi
if $NEED_MAIL && command -v postconf >/dev/null; then
  mn=$(postconf -h mynetworks 2>/dev/null)
  if [[ $mn == *0.0.0.0/0* || $mn == *::/0* ]]; then
    warn "Postfix is an OPEN RELAY (mynetworks = $mn) — anyone can send spam through it"
    ask_yn "   Restrict mynetworks to this machine?" && postconf -e 'mynetworks = 127.0.0.0/8 [::ffff:127.0.0.0]/104 [::1]/128' && run systemctl reload postfix && log "Postfix: no longer an open relay"
  fi
  postconf -e 'smtpd_relay_restrictions = permit_mynetworks, permit_sasl_authenticated, defer_unauth_destination' 'disable_vrfy_command = yes' 'smtpd_helo_required = yes' 2>>"$LOG" && run systemctl reload postfix
  { echo "--- Postfix: inet_interfaces / mynetworks / TLS ---"; postconf inet_interfaces mynetworks smtpd_tls_security_level 2>/dev/null | sed 's/^/   /'; echo; } >>"$REPORT"
fi
if $NEED_MAIL && [[ -f /etc/dovecot/conf.d/10-auth.conf ]]; then
  backup_file /etc/dovecot/conf.d/10-auth.conf
  set_conf /etc/dovecot/conf.d/10-auth.conf disable_plaintext_auth yes
  svc_restart_ok dovecot && log "Dovecot: no plaintext passwords over unencrypted connections" || warn "dovecot didn't restart — check 10-auth.conf"
fi
if $NEED_NFS && [[ -f /etc/exports ]]; then
  grep -nE '^[[:space:]]*[^#]' /etc/exports | grep -E '[[:space:]]\*|\(\*|insecure|no_all_squash|rw' | while IFS= read -r l; do
    warn "NFS export to review (open to everyone / insecure / writable): $l"; done
fi
if $NEED_PRINT && [[ -f /etc/cups/cupsd.conf ]] && grep -qE '^[[:space:]]*(Port[[:space:]]+631|Listen[[:space:]]+(0\.0\.0\.0|\*|\[::\]):631)' /etc/cups/cupsd.conf; then
  warn "CUPS (printing) accepts connections from the network"
  if ask_yn "   Make CUPS local-only (Listen localhost:631)? (no if other computers must print through it)"; then
    backup_file /etc/cups/cupsd.conf; sed -i -E 's/^[[:space:]]*(Port[[:space:]]+631|Listen[[:space:]]+(0\.0\.0\.0|\*|\[::\]):631)/Listen localhost:631/' /etc/cups/cupsd.conf
    svc_restart_ok cups && log "CUPS: local-only" || warn "cups didn't restart"
  fi
fi
if $NEED_DNS && [[ -f /etc/bind/named.conf.options ]]; then
  grep -qE 'recursion[[:space:]]+yes' /etc/bind/named.conf.options && review "[!] BIND: recursion yes — set 'recursion no;' if this is only an authoritative server"
  grep -qE 'allow-query[[:space:]]*\{[[:space:]]*any' /etc/bind/named.conf.options && review "BIND: allow-query { any; } — fine for public zones, otherwise limit it"
fi
# ---- Docker (only if kept): privileged containers / host mounts ----
if command -v docker >/dev/null 2>&1; then
  { echo "--- Docker containers & images (a privileged container or one mounting / is a root backdoor) ---"
    docker ps -a --format '   {{.Names}}  {{.Image}}  {{.Status}}' 2>/dev/null
    for c in $(docker ps -aq 2>/dev/null); do
      docker inspect -f '{{.Name}} privileged={{.HostConfig.Privileged}} binds={{.HostConfig.Binds}}' "$c" 2>/dev/null | grep -E 'privileged=true|binds=\[/:' | sed 's/^/   [!] /'
    done
    docker images --format '   image: {{.Repository}}:{{.Tag}}' 2>/dev/null; echo; } >>"$REPORT"
fi

#--------------------------- PROHIBITED SOFTWARE ------------------------------
section "Prohibited & hacking tools"
# Classic CyberPatriot point-scorers. safe_purge refuses anything that would drag a
# desktop/critical package with it, and pin_orphans keeps a later autoremove harmless.
PROHIBITED=(
  john john-data johnny hashcat hydra hydra-gtk medusa ncrack
  aircrack-ng kismet reaver wifite cowpatty pixiewps bully fern-wifi-cracker
  fcrackzip lcrack rarcrack sipcrack pdfcrack
  nmap zenmap masscan nikto wpscan dirb gobuster dmitry
  ophcrack ophcrack-cli chntpw crunch cupp cewl
  hping3 nbtscan ettercap-common ettercap-graphical ettercap-text-only dsniff
  netcat netcat-traditional netcat-openbsd ncat socat sbd cryptcat pnetcat
  nc6 netcat6 sock socket
  metasploit-framework armitage sqlmap beef-xss set
  wireshark wireshark-qt tshark tcpdump ngrep
  gnome-games aisleriot gnome-mahjongg gnome-mines gnome-sudoku gnome-chess five-or-more four-in-a-row
  gnome-2048 gnome-klotski gnome-nibbles gnome-robots gnome-taquin gnome-tetravex hitori iagno
  lightsoff quadrapassel swell-foop tali
  freeciv freeciv-client-gtk wesnoth wesnoth-core
  hunt dsniff zaproxy burpsuite
  nis talk talkd ytalk finger fingerd rsh-client rsh-server rsh-redone-client rsh-redone-server
  rlogin rusersd rwhod rexec rstat
  prelink
  p0f yersinia macchanger driftnet netdiscover arp-scan sslstrip mitmproxy bettercap responder
  wapiti skipfish zmap amap thc-ipv6 unicornscan wfuzz ffuf feroxbuster sqlninja
  steghide stegosuite outguess tor torbrowser-launcher proxychains proxychains4
  teamviewer anydesk rustdesk
  pwncat rustscan dnsenum dnsrecon fierce enum4linux smbmap crackmapexec netexec evil-winrm impacket-scripts python3-impacket
  responder bloodhound sliver ligolo-ng chisel ngrok frpc i2p i2pd anonsurf xmrig
  rdesktop freerdp2-x11 tigervnc-viewer hexchat irssi weechat pidgin
  wine wine64 wine32 steam steam-installer lutris dosbox
  minetest supertux supertuxkart 0ad pingus frozen-bubble kpat ksudoku kmines gnuchess xboard openttd
  nethack-console bsdgames pacman4console moon-buggy ninvaders greed freedoom chromium-bsu extremetuxracer
  neverball neverputt armagetronad openarena hedgewars warzone2100 lincity-ng
  deluge deluged transmission-cli transmission-daemon transmission-gtk qbittorrent rtorrent ktorrent amule
  frostwire vuze
)
PROHIBITED+=(logkeys xspy lkl uberkey THC-Keylogger)
# Ask before removing a 'prohibited' tool the README says is needed (e.g. Wireshark)
if ${README_OK:-false}; then
  tail_re=')$'
  README_SENT=$(readme_sentences)
  for p in "${PROHIBITED[@]}"; do
    is_installed "$p" || continue
    in_list "$p" "${AUTH_ALL[@]}" && continue          # a username, not a program
    hit=""
    for w in "$p" "$(sed -E 's/-(qt|gtk|common|cli|client|daemon|core|data|graphical|text-only|framework|traditional|openbsd)$//' <<<"$p")"; do
      [[ ${#w} -lt 4 || " set sock socket talk hunt finger john nis " == *" $w "* ]] && continue   # too generic to search for
      hit=$(grep -m1 -iwF -- "$w" <<<"$README_SENT") && break
    done
    [[ -z $hit ]] && continue
    if grep -qiE 'prohibit|not (be )?(allowed|permitted|authori[sz]ed)|unauthori[sz]ed|uninstall|remove|must not|should not|do not|don.t|banned|hacking tool' <<<"$hit" \
       && ! grep -qiE 'except|other than|aside from|besides|but not' <<<"$hit"; then
      info "README says '$p' isn't allowed — removing it as usual"; continue
    fi
    echo "${Y}   README mentions '$p':${N} ${hit:0:160}"
    if ask_yn "   Keep '$p'? (y = the README needs it, n = remove it)"; then
      PROTECT_PKG_RE="${PROTECT_PKG_RE%"$tail_re"}|${p//./\\.}$tail_re"
      log "Keeping $p — the README mentions it"; review "Kept $p because the README says: ${hit:0:160}"
    fi
  done
fi
for p in "${PROHIBITED[@]}"; do safe_purge "$p"; done
for app in "${FLATPAK_REMOVE[@]}"; do
  flatpak uninstall --system -y --noninteractive "$app" >>"$LOG" 2>&1 && log "Removed Flatpak app $app" || warn "Could not remove Flatpak app $app"
done
for sn in "${SNAP_REMOVE[@]}"; do snap remove --purge "$sn" >>"$LOG" 2>&1 && log "Removed snap $sn" || warn "Could not remove snap $sn"; done
{ echo "--- Per-user Flatpak apps (remove prohibited ones as that user: flatpak uninstall --user APP) ---"
  if command -v flatpak >/dev/null; then for u in $(human_users); do
    runuser -u "$u" -- flatpak list --user --app --columns=application 2>/dev/null | sed "s/^/   $u: /"; done; fi
  echo; } >>"$REPORT"
review "[!] If README lists a network tool (nmap/wireshark/tcpdump) or a game as REQUIRED and you did not keep it above, reinstall it."

# Leftover nc binary that no package owns (after the netcat packages are gone)
if [[ -L /usr/bin/nc || -e /usr/bin/nc ]] && ! pkg_owned /usr/bin/nc && ! is_installed netcat-openbsd && ! is_installed netcat-traditional; then
  quarantine /usr/bin/nc && log "Quarantined leftover /usr/bin/nc (no package owns it)"
fi

# Telnet server (never leave a telnet *server*; client is usually harmless)
if ! $NEED_TELNET; then
  svc_disable inetutils-telnetd telnetd
  for p in telnetd inetutils-telnetd telnetd-ssl; do safe_purge "$p"; done
fi
# inetd super-servers (unless a service that needs them is active)
if ! $NEED_TELNET && ! $NEED_FTP; then
  svc_disable openbsd-inetd xinetd inetutils-inetd
  for p in openbsd-inetd xinetd inetutils-inetd rlinetd; do safe_purge "$p"; done
fi
# Remote desktop if not required
if ! $NEED_VNC; then
  svc_disable x11vnc xrdp vnc4server tightvncserver
  for p in x11vnc vnc4server tightvncserver tigervnc-standalone-server tigervnc-scraping-server xrdp; do safe_purge "$p"; done
fi

#------------------------- UNWANTED / SPY SOFTWARE ----------------------------
section "Privacy / telemetry / backdoors"
svc_disable apport whoopsie kerneloops
for p in popularity-contest apport whoopsie kerneloops; do safe_purge "$p"; done
# Zeitgeist activity logger
for p in zeitgeist zeitgeist-core zeitgeist-datahub; do safe_purge "$p"; done
log "Usage/crash reporters (popularity-contest etc.) and activity loggers removed or disabled"
pin_orphans

#--------------------------- STARTUP PERSISTENCE ------------------------------
section "Startup items, cron & services audit"
build_pkgfiles
# rc.local
if [[ -f /etc/rc.local ]] && grep -qvE '^[[:space:]]*(#|exit 0|$)' /etc/rc.local; then
  { echo "--- /etc/rc.local commands (run as root at every boot) ---"; grep -vE '^[[:space:]]*(#|$)' /etc/rc.local | sed 's/^/   /'; echo; } >>"$REPORT"
  warn "/etc/rc.local runs these commands as root at every boot:"
  grep -vE '^[[:space:]]*(#|$)' /etc/rc.local | sed 's/^/        /'
  if ask_yn "   Neutralize /etc/rc.local? (yes unless the README needs these commands)"; then
    backup_file /etc/rc.local; cp -a /etc/rc.local "$QUAR/etc_rc.local" 2>/dev/null
    printf '#!/bin/sh -e\nexit 0\n' >/etc/rc.local; chmod 755 /etc/rc.local; log "Neutralized /etc/rc.local (copy in $QUAR)"
  fi
fi
# crontabs — never blindly wiped: shown for review, obvious reverse shells flagged
{ echo "--- Scheduled tasks (cron/at). Look for curl|wget|bash -i|nc|/dev/tcp|base64 ---"
  for d in /etc/cron.d /etc/cron.hourly /etc/cron.daily /etc/cron.weekly /etc/cron.monthly; do
    [[ -d $d ]] && grep -rslE 'curl|wget|/dev/tcp|nc |ncat|bash -i|base64|python -c|perl -e' "$d" 2>/dev/null | sed "s/^/   suspicious: /"
  done
  echo "  /etc/crontab:"; grep -vE '^[[:space:]]*(#|$)' /etc/crontab 2>/dev/null | sed 's/^/     /'
  for u in root $(human_users); do
    c=$(crontab -l -u "$u" 2>/dev/null | grep -vE '^[[:space:]]*(#|$)')
    [[ -n $c ]] && echo "  crontab ($u):" && sed 's/^/     /' <<<"$c"
  done
  echo; } >>"$REPORT"

# Prints why a command looks malicious (line 1) plus "FILE:<path>" for each unpackaged
# file it runs. No output = looks fine. Used for cron, systemd and autostart entries.
cron_job_problem() { # COMMAND [extra-reason]
  local cmd=$1 why=${2:-} p files=()
  grep -qEi -- "$SUSP" <<<"$cmd" && why+="${why:+; }reverse-shell/downloader pattern"
  grep -qEi -- '(python[0-9.]*|perl|ruby|php|node|bash|sh)[[:space:]]+[^-/[:space:]][^[:space:]]*\.(py|pl|rb|php|js|sh)([[:space:]]|$)' <<<"$cmd" \
    && why+="${why:+; }runs a script by relative path"
  while IFS= read -r p; do
    [[ -f $p ]] || continue
    pkg_owned "$p" && continue
    is_protected "$p" && continue
    why+="${why:+; }runs $p (no package installed it)"; files+=("$p")
  done < <(grep -oE '/[A-Za-z0-9._+@/-]+' <<<"$cmd" | sort -u)
  [[ -z $why ]] && return 0
  printf '%s\n' "$why"; ((${#files[@]})) && printf 'FILE:%s\n' "${files[@]}"
  return 0
}
# stop + quarantine the files a bad job runs (like: pkill -f kneelB4zod.py; rm kneelB4zod.py)
disable_job_files() { local f; for f in "$@"; do kill_running "$f"; quarantine "$f" && log "Stopped & quarantined $f"; done; }

section "Cron jobs (e.g. '* * * * * root python3 /usr/share/zod/kneelB4zod.py')"
CRON_HITS=0
for cf in /etc/crontab /etc/cron.d/*; do
  [[ -f $cf ]] || continue
  is_protected "$cf" && continue
  note=""; [[ $cf != /etc/crontab ]] && ! pkg_owned "$cf" && note="cron file not installed by any package"
  mapfile -t CL <"$cf"
  for ln in "${CL[@]}"; do
    t=${ln#"${ln%%[![:space:]]*}"}
    [[ -z $t || $t == \#* || $t =~ ^[A-Za-z_][A-Za-z0-9_]*[[:space:]]*= ]] && continue
    read -r f1 f2 f3 f4 f5 f6 rest <<<"$t"
    if [[ $f1 == @* ]]; then cmd="$f3 $f4 $f5 $f6 $rest"; else cmd=$rest; fi
    out=$(cron_job_problem "$cmd" "$note"); [[ -z $out ]] && continue
    why=$(head -1 <<<"$out"); mapfile -t jf < <(sed -n 's/^FILE://p' <<<"$out")
    ((CRON_HITS++))
    echo "${Y}   $cf:${N} $t"; echo "      why: $why"
    review "[!] Suspicious cron job in $cf ($why): $t"
    if ask_yn "   Disable this cron job${jf:+ and stop/quarantine ${jf[*]}}?"; then
      backup_file "$cf"; comment_line "$cf" "$ln" "disabled by CP script"
      disable_job_files "${jf[@]}"; log "Disabled cron job in $cf: $t"
    fi
  done
done
# Per-user crontabs (crontab -u USER -l)
for ct in /var/spool/cron/crontabs/*; do
  [[ -f $ct ]] || continue
  cu=$(basename "$ct")
  if ! id "$cu" &>/dev/null; then quarantine "$ct" && warn "Quarantined crontab of non-existent user '$cu'"; continue; fi
  tmpct=$(mktemp); crontab -l -u "$cu" >"$tmpct" 2>/dev/null; changed=0
  mapfile -t CL <"$tmpct"
  for ln in "${CL[@]}"; do
    t=${ln#"${ln%%[![:space:]]*}"}
    [[ -z $t || $t == \#* || $t =~ ^[A-Za-z_][A-Za-z0-9_]*[[:space:]]*= ]] && continue
    read -r f1 f2 f3 f4 f5 rest <<<"$t"
    if [[ $f1 == @* ]]; then cmd="$f2 $f3 $f4 $f5 $rest"; else cmd=$rest; fi
    out=$(cron_job_problem "$cmd"); [[ -z $out ]] && continue
    why=$(head -1 <<<"$out"); mapfile -t jf < <(sed -n 's/^FILE://p' <<<"$out")
    ((CRON_HITS++))
    echo "${Y}   crontab of $cu:${N} $t"; echo "      why: $why"
    review "[!] Suspicious job in $cu's crontab ($why): $t"
    if ask_yn "   Disable this cron job${jf:+ and stop/quarantine ${jf[*]}}?"; then
      comment_line "$tmpct" "$ln" "disabled by CP script"; changed=1; disable_job_files "${jf[@]}"
    fi
  done
  if ((changed)); then
    cp -a "$ct" "$BACKUP/crontab.$cu" 2>/dev/null
    crontab -u "$cu" "$tmpct" >>"$LOG" 2>&1 && log "Updated $cu's crontab (bad jobs commented out)"
  fi
  rm -f "$tmpct"
done
((CRON_HITS)) || info "No suspicious cron jobs found."
# Scripts dropped into the cron.daily/hourly/... folders
CRONDIR_FILES=()
for d in /etc/cron.hourly /etc/cron.daily /etc/cron.weekly /etc/cron.monthly /etc/cron.yearly; do
  for f in "$d"/*; do
    [[ -f $f ]] || continue; is_protected "$f" && continue
    # unpackaged script, or a package's script that now contains a reverse shell (modified!)
    if ! pkg_owned "$f" || grep -qEi -- "$REVSH" "$f" 2>/dev/null; then CRONDIR_FILES+=("$f"); fi
  done
done
quarantine_files "scripts in /etc/cron.hourly|daily|weekly|monthly that no package installed (or that contain a reverse shell)" "${CRONDIR_FILES[@]}"
{ echo "--- at jobs (atq) ---"; atq 2>/dev/null | sed 's/^/   /'
  echo "--- /etc/anacrontab ---"; grep -vE '^[[:space:]]*(#|$)' /etc/anacrontab 2>/dev/null | sed 's/^/   /'; echo; } >>"$REPORT"

section "/etc/init.d boot scripts"
# Every normal init script comes from a package — anything else is suspect.
INITD_HITS=0
for f in /etc/init.d/*; do
  [[ -f $f ]] || continue
  case $(basename "$f") in README|skeleton|.depend.*) continue ;; esac
  pkg_owned "$f" && continue; is_protected "$f" && continue
  ((INITD_HITS++)); n=$(basename "$f")
  warn "Init script not installed by any package: $f"
  grep -vE '^[[:space:]]*(#|$)' "$f" | head -8 | sed 's/^/        /'
  if ask_yn "   Disable & quarantine $f ? (no if the README needs it)"; then
    systemctl disable --now "$n" >>"$LOG" 2>&1; run update-rc.d -f "$n" remove
    quarantine "$f" && log "Quarantined init script $f"
  fi
done
((INITD_HITS)) || info "No unpackaged scripts in /etc/init.d."

section "Desktop autostart entries"
AUTO_HITS=0
for f in /etc/xdg/autostart/*.desktop /home/*/.config/autostart/*.desktop /root/.config/autostart/*.desktop; do
  [[ -f $f ]] || continue
  pkg_owned "$f" && continue; is_protected "$f" && continue
  ex=$(grep -m1 -E '^[[:space:]]*Exec=' "$f" | cut -d= -f2-)
  note=""; [[ $f == /etc/* ]] && note="system autostart entry not installed by any package"
  out=$(cron_job_problem "$ex" "$note"); [[ -z $out ]] && continue
  why=$(head -1 <<<"$out"); mapfile -t jf < <(sed -n 's/^FILE://p' <<<"$out")
  ((AUTO_HITS++))
  warn "Suspicious autostart entry $f ($why)"; echo "        Exec=$ex"
  review "[!] Autostart entry $f: Exec=$ex ($why)"
  if ask_yn "   Quarantine this autostart entry${jf:+ and stop/quarantine ${jf[*]}}?"; then
    disable_job_files "${jf[@]}"; quarantine "$f" && log "Quarantined autostart entry $f"
  fi
done
((AUTO_HITS)) || info "No suspicious autostart entries."
run systemctl daemon-reload
# cron/at access
( cd /etc || exit; rm -f cron.deny at.deny; printf 'root\n' >cron.allow; printf 'root\n' >at.allow; chown root:root cron.allow at.allow; chmod 600 cron.allow at.allow )
log "cron/at restricted to root"
# Lock down ownership & permissions on all cron/at locations
for f in /etc/crontab /etc/cron.allow /etc/at.allow; do [[ -e $f ]] && { chown root:root "$f"; chmod 600 "$f"; }; done
for d in /etc/cron.d /etc/cron.hourly /etc/cron.daily /etc/cron.weekly /etc/cron.monthly /etc/cron.yearly; do
  [[ -d $d ]] && { chown root:root "$d"; chmod 700 "$d"; }
done
[[ -d /var/spool/cron/crontabs ]] && { chown root:crontab /var/spool/cron/crontabs 2>/dev/null; chmod 1730 /var/spool/cron/crontabs 2>/dev/null; }
[[ -d /etc/cron.d ]] && find /etc/cron.d -type f -exec chmod 600 {} \; 2>/dev/null
log "cron file/directory ownership & permissions hardened (root-owned, not world-accessible)"
# Enabled services that listen but aren't required — just list them
{ echo "--- Enabled services (disable anything you don't recognize) ---"; systemctl list-unit-files --type=service --state=enabled --no-legend 2>/dev/null | awk '{print "   " $1}'; echo
  echo "--- Listening sockets (match each to an authorized service) ---"; (ss -tulpnH 2>/dev/null || netstat -tulpn 2>/dev/null) | sed 's/^/   /'; echo; } >>"$REPORT"

#--------------------- SSH KEYS & BACKDOOR PERSISTENCE ------------------------
section "SSH keys & persistence backdoors"
# Attackers' #1 Linux persistence trick is dropping their public key into a
# user's authorized_keys. Every planted key is usually a scored vulnerability.

# Every home folder in /etc/passwd (system accounts too, e.g. /var/www/.ssh) plus wherever sshd's
# AuthorizedKeysFile points (an attacker can move it to /etc/ssh/keys/%u or /tmp/.k)
load_akf_patterns
mapfile -t AKFILES < <( { find /home /root /etc/ssh -xdev \( -name authorized_keys -o -name authorized_keys2 \) -type f 2>/dev/null
  while IFS=: read -r n _ uid _ _ h _; do
    [[ -n $h ]] || continue
    while IFS= read -r kf; do [[ -f $kf ]] && printf '%s\n' "$kf"; done < <(user_keyfiles "$n" "$h" "$uid")
  done < <(grep -vE '^[+-]' /etc/passwd); } | awk '!s[$0]++')
if ((${#AKFILES[@]})); then
  review "--- SSH authorized_keys found (each line = someone who can log in with NO password) ---"
  for akf in "${AKFILES[@]}"; do
    nkeys=$(grep -cvE '^[[:space:]]*(#|$)' "$akf" 2>/dev/null)
    ((nkeys)) || continue
    owner=$(stat -c '%U' "$akf" 2>/dev/null)
    echo "${Y}   $akf (owner: $owner, $nkeys key(s))${N}"
    review "  $akf  (owner=$owner, $nkeys key)"
    while read -r keyline; do
      [[ -z $keyline || $keyline == \#* ]] && continue
      review "      key: ...${keyline: -50}"
    done <"$akf"
    if ask_yn "   Remove ALL SSH keys from $akf? (do this unless YOU put a key there)"; then
      backup_file "$akf"; cp -a "$akf" "$QUAR/$(echo "$akf" | tr / _)" 2>/dev/null; : >"$akf"
      log "Cleared planted SSH keys from $akf (backup in $QUAR)"
    else review "    (kept $akf — verify these keys are yours)"; fi
  done
  review ""
else info "No authorized_keys files found."; fi

# .ssh directory / key permissions
for d in /home/*/.ssh /root/.ssh; do
  [[ -d $d ]] || continue; u=$(stat -c '%U' "$(dirname "$d")")
  chown -R "$u": "$d" 2>/dev/null; chmod 700 "$d" 2>/dev/null
  chmod 600 "$d"/authorized_keys* "$d"/id_* 2>/dev/null; chmod 644 "$d"/*.pub 2>/dev/null
done
info "Tightened ~/.ssh permissions (700 dir, 600 keys)"

# ld.so.preload — classic userland-rootkit hook
if [[ -s /etc/ld.so.preload ]]; then
  backup_file /etc/ld.so.preload
  review "[!] /etc/ld.so.preload is NOT empty (rootkit hook?): $(tr '\n' ' ' </etc/ld.so.preload)"
  if grep -qvE '^[[:space:]]*(#|$)' /etc/ld.so.preload; then
    warn "/etc/ld.so.preload contains entries (often a rootkit). Saved a backup; review it in REVIEW-ME.txt."
    sed 's/^/        /' /etc/ld.so.preload
    grep -qE '/tmp/|/dev/shm/|/var/tmp/|/home/' /etc/ld.so.preload && echo "        ^ points into a writable folder — almost certainly a rootkit"
    if ask_yn "   Empty /etc/ld.so.preload? (yes unless the README needs it — normally it doesn't exist)"; then
      cp -a /etc/ld.so.preload "$QUAR/ld.so.preload"; : >/etc/ld.so.preload
      log "Emptied /etc/ld.so.preload (copy in $QUAR)"
    fi
  fi
fi

# systemd persistence (the modern replacement for evil cron jobs)
section "systemd units & timers"
{ echo "--- Enabled systemd TIMERS (modern persistence — verify each) ---"
  systemctl list-timers --all --no-legend 2>/dev/null | sed 's/^/   /'
  echo "--- Unit files under /etc/systemd/system (admin-added — scrutinize) ---"
  find /etc/systemd/system -maxdepth 2 \( -name '*.service' -o -name '*.timer' \) 2>/dev/null | sed 's/^/   /'
  echo; } >>"$REPORT"
declare -A UNITC=() SEENDIR=()
for base in /etc/systemd/system /run/systemd/system /lib/systemd/system /usr/lib/systemd/system; do
  [[ -d $base ]] || continue
  rb=$(readlink -f "$base"); [[ -n ${SEENDIR[$rb]:-} ]] && continue; SEENDIR[$rb]=1   # /lib == /usr/lib on Debian 12
  while IFS= read -r unit; do
    ru=$(readlink -f "$unit")
    if pkg_owned "$ru"; then   # package units may mention /tmp etc. — only flag a real reverse shell
      grep -qEi -- "^[[:space:]]*Exec[A-Za-z]*=.*($REVSH)" "$ru" && UNITC[$ru]="a PACKAGE unit that now runs a reverse shell (modified!)"
    else UNITC[$ru]="runs a reverse-shell/downloader command"; fi
  done < <(grep -rslEi "^[[:space:]]*Exec[A-Za-z]*=.*($SUSP)" "$rb" 2>/dev/null)
done
for unit in /etc/systemd/system/*.{service,timer,socket,path} /lib/systemd/system/*.{service,timer} \
            /home/*/.config/systemd/user/*.{service,timer} /root/.config/systemd/user/*.{service,timer}; do
  [[ -f $unit && ! -L $unit ]] || continue
  ru=$(readlink -f "$unit"); pkg_owned "$ru" && continue
  [[ -n ${UNITC[$ru]:-} ]] || UNITC[$ru]="unit file not installed by any package"
done
for unit in "${!UNITC[@]}"; do
  is_protected "$unit" && continue
  uname=$(basename "$unit")
  ex=$(grep -hE '^[[:space:]]*(Exec[A-Za-z]*|OnCalendar|OnBootSec|OnUnitActiveSec|Unit)=' "$unit" 2>/dev/null | head -4)
  out=$(cron_job_problem "$ex"); jf=(); mapfile -t jf < <(sed -n 's/^FILE://p' <<<"$out")
  warn "systemd unit $unit: ${UNITC[$unit]}"
  sed 's/^/        /' <<<"$ex"
  review "[!] Suspicious systemd unit: $unit (${UNITC[$unit]})"; review "$(sed 's/^/      /' <<<"$ex")"
  if ask_yn "   Disable & quarantine $uname${jf:+ and stop/quarantine ${jf[*]}}? (no if the README needs it)"; then
    case $unit in /home/*|/root/*) ;; *) systemctl disable --now "$uname" >>"$LOG" 2>&1 ;; esac
    disable_job_files "${jf[@]}"
    quarantine "$unit" && log "Quarantined systemd unit $unit"
  fi
done
run systemctl daemon-reload

# Shell / profile persistence
section "Login-script persistence"
RC_FILES=(/etc/profile /etc/bash.bashrc /etc/environment)
for f in /etc/profile.d/* /etc/update-motd.d/*; do [[ -f $f ]] && RC_FILES+=("$f"); done
for h in /root /home/*; do
  for n in .bashrc .bash_profile .bash_login .profile .bash_logout .bash_aliases .zshrc .xprofile .xsessionrc; do
    [[ -f "$h/$n" ]] && RC_FILES+=("$h/$n")
  done
done
HITS=0
for f in "${RC_FILES[@]}"; do
  is_protected "$f" && continue
  pkg_owned "$(readlink -f "$f")" && ! pkg_file_modified "$f" && continue   # e.g. Ubuntu's 50-motd-news uses wget legitimately
  mapfile -t hl < <(grep -nEi -- "$SUSP|^[[:space:]]*alias[[:space:]]+(sudo|su|passwd|ls|cd|cat|apt|apt-get|ufw|systemctl|ps|ss|netstat)=" "$f" 2>/dev/null)
  for h in "${hl[@]}"; do
    n=${h%%:*}; l=${h#*:}
    [[ $l =~ ^[[:space:]]*# ]] && continue
    # "alias ls='ls --color=auto'" is Debian's default — an alias that just runs itself is fine
    if ! grep -qEi -- "$SUSP" <<<"$l" && [[ $l =~ alias[[:space:]]+([A-Za-z-]+)=[\'\"]?([^[:space:]\'\"]*) ]] \
       && [[ ${BASH_REMATCH[2]} == "${BASH_REMATCH[1]}" ]]; then continue; fi
    ((HITS++))
    warn "Suspicious line in startup file $f (line $n): $l"
    if ask_yn "   Comment out that line?"; then
      backup_file "$f"; sed -i "${n}s/^/# disabled by CP script: /" "$f"; log "Commented out line $n of $f"
    fi
  done
done
((HITS==0)) && info "No reverse-shell/downloader lines or command-hijacking aliases in login scripts."

# PATH sanity: a PATH containing '.' or an empty entry runs programs from the current folder.
# (The files are only READ — running them could execute a planted backdoor as root.)
PATHRE="PATH=[\"']?(\\.|:)|::|:\\.(:|[\"']|[[:space:]]|\$)|:[\"']?([[:space:]]|\$)"
while IFS= read -r hit; do review "[!] PATH contains '.' or an empty entry (fix it): $hit"; done < <(
  grep -HnE '^[^#]*PATH=' /etc/environment /etc/profile /etc/bash.bashrc /etc/profile.d/* /root/.bashrc /root/.profile /root/.bash_profile 2>/dev/null \
  | grep -E -- "$PATHRE")

#---------------------- BACKDOOR PROCESSES & PORTS ----------------------------
section "Backdoor processes & listening ports"
echo "   Each hit is shown with the reason. Only say yes to things you recognize as malicious"
echo "   (a script from a weird folder, netcat, something listening on an odd port)."
# Like 'ss -tulnp' + 'pkill -f': finds programs/scripts no package installed that are
# running (or listening on a port), shows them, and asks before killing anything.
declare -A LISTEN=()
while IFS= read -r l; do
  la=$(awk '{print $1 " " $5}' <<<"$l")
  for pid in $(grep -oE 'pid=[0-9]+' <<<"$l" | cut -d= -f2 | sort -u); do LISTEN[$pid]+="$la, "; done
done < <(ss -tulpnH 2>/dev/null)
{ echo "--- Listening ports and the program behind each (forensics often asks about these) ---"
  for pid in "${!LISTEN[@]}"; do
    exe=$(readlink "/proc/$pid/exe" 2>/dev/null); tag=""
    [[ -n $exe ]] && ! pkg_owned "${exe% (deleted)}" && tag="   <-- NOT from any package"
    printf '   pid %-7s %-40s %s%s\n' "$pid" "${exe:-?}" "${LISTEN[$pid]%, }" "$tag"
  done; echo; } >>"$REPORT"
INTERP_RE='^(python[0-9.]*|perl[0-9.]*|ruby[0-9.]*|php[0-9.]*|node|nodejs|lua[0-9.]*|bash|sh|dash|zsh|ksh|busybox)$'
NETCAT_RE='^(nc|nc\.traditional|nc\.openbsd|netcat|ncat|socat|cryptcat|sbd)$'
NFLAG=0
for d in /proc/[0-9]*; do
  pid=${d#/proc/}
  [[ -n ${SAFE_PID[$pid]:-} ]] && continue
  ppid=$(awk '/^PPid:/{print $2}' "$d/status" 2>/dev/null)
  [[ $ppid == "$$" ]] && continue                            # this script's own helpers
  exe=$(readlink "$d/exe" 2>/dev/null) || continue          # kernel threads have no exe
  argv=(); mapfile -d '' -t argv 2>/dev/null <"$d/cmdline" || continue
  ((${#argv[@]})) || continue
  cmd="${argv[*]}"
  is_protected "$exe $cmd" && continue
  [[ $exe == /snap/* ]] && continue
  real=${exe% (deleted)}; base=$(basename "$real"); why=""; files=(); skip=0
  if [[ $exe == *" (deleted)" ]]; then
    # a package upgrade replaces a running program's file — that's normal, not malware
    if ! { [[ -f $real ]] && pkg_owned "$real"; }; then why="its program was deleted from disk while running (malware trick)"; fi
  elif [[ -f $real ]] && ! pkg_owned "$real"; then why="program not installed by any package"; files+=("$real"); fi
  if [[ $base =~ $NETCAT_RE ]]; then why+="${why:+; }netcat/socat (backdoor tool)"
  elif [[ $base =~ $INTERP_RE ]]; then
    for a in "${argv[@]:1}"; do
      [[ -z $a || $a == -* ]] && continue
      [[ $a == /* ]] || a=$(readlink -f -- "$d/cwd/$a" 2>/dev/null)
      [[ -n $a && -f $a ]] || continue
      if [[ $a == "$SELF" ]] || is_protected "$a"; then skip=1; break; fi
      pkg_owned "$a" && continue
      why+="${why:+; }runs script $a (no package installed it)"; files+=("$a")
    done
    ((skip)) && continue
    [[ -z $why && -n ${LISTEN[$pid]:-} ]] && why="shell/interpreter listening on the network"
  fi
  [[ -z $why ]] && continue
  [[ -n ${LISTEN[$pid]:-} ]] && why+="; LISTENING on ${LISTEN[$pid]%, }"
  ((NFLAG++))
  puser=$(stat -c %U "$d" 2>/dev/null)
  unit=$(sed -n 's#^0::/system\.slice/\(.*\.service\)$#\1#p' "$d/cgroup" 2>/dev/null)
  echo "${Y}   PID $pid ($puser): ${cmd:0:160}${N}"; echo "      why: $why"; [[ -n $unit ]] && echo "      started by: $unit"
  review "[!] Suspicious process PID $pid user=$puser: $cmd  ($why)${unit:+  service=$unit}"
  if ask_yn "   Kill it${files:+, quarantine ${files[*]}}${unit:+, and disable $unit}? (NO unless you're sure — the wrong kill can log you out)"; then
    [[ -n $unit ]] && systemctl disable --now "$unit" >>"$LOG" 2>&1
    kill -9 "$pid" 2>/dev/null
    disable_job_files "${files[@]}"
    log "Killed suspicious process $pid: ${cmd:0:120}"
  fi
done
((NFLAG)) || info "No suspicious processes or listening backdoors found."

#------------------------ MEDIA, ARCHIVES & TOOLS -----------------------------
section "Media, archives & unauthorized files (whole disk)"
# Searches EVERYWHERE (not just /home) and skips files a package installed, so system
# sounds/icons are never offered — only planted or downloaded files show up.
SCAN_ROOTS=(/ /home /root /opt /srv /var /tmp /usr)
PRUNE=(-path /proc -o -path /sys -o -path /dev -o -path /run -o -path /snap -o -path /var/lib/flatpak
       -o -path /var/lib/docker -o -path /var/cache -o -path /var/log -o -path /var/lib/dpkg -o -path /var/lib/apt
       -o -path /usr/lib -o -path /usr/src -o -path /root/cp-backups -o -path "$QUAR" -o -path "$OUT"
       -o -path '*/.cache' -o -path '*/.mozilla' -o -path '*/.local/share/flatpak' -o -name node_modules
       -o -name site-packages -o -name dist-packages)
# Files of a README-required website / Samba share are its content, not "prohibited media"
$NEED_WEB && PRUNE+=(-o -path /var/www -o -path /srv/www -o -path /srv/http)
if $NEED_SAMBA && command -v testparm >/dev/null; then
  while IFS= read -r sp; do [[ -d $sp && $sp != / && $sp != /home ]] && PRUNE+=(-o -path "$sp"); done \
    < <(testparm -s 2>/dev/null | awk -F' = ' '/^[[:space:]]*path = /{print $2}')
fi
fs_find() { find "${SCAN_ROOTS[@]}" -xdev \( "${PRUNE[@]}" \) -prune -o "$@" -print 2>/dev/null | sort -u; }
build_pkgfiles

MEDIA_EXT='mp3|mp4|m4a|m4b|aac|flac|ogg|oga|opus|wav|wma|aiff?|mid|midi|mov|avi|mkv|flv|wmv|mpe?g|webm|m4v|3gp|vob|gif|bmp'
mapfile -t MEDIA < <(fs_find -type f -regextype posix-extended -iregex ".*\.(${MEDIA_EXT})" | not_pkg_owned)
quarantine_files "media files (audio/video) that no package installed" "${MEDIA[@]}"

mapfile -t PICS < <(find /home /root -xdev \( -path '*/.cache' -o -path '*/.mozilla' -o -path '*/.config' -o -path '*/.local/share' \
    -o -path '*/.icons' -o -path '*/.themes' -o -path '*/.thumbnails' -o -path "$OUT" \) -prune -o \
    -type f -regextype posix-extended -iregex '.*\.(jpe?g|png|tiff?|heic|webp)' -print 2>/dev/null)
quarantine_files "picture files in home folders (only quarantine ones the README prohibits — pick [e]ach or [n]one if unsure)" "${PICS[@]}"

ARCH_RE='.*\.(zip|rar|7z|tar|tgz|tbz2?|txz|tar\.(gz|bz2|xz|zst)|deb|whl|jar|apk|exe|msi)'
mapfile -t ARCH < <(fs_find -type f -regextype posix-extended -iregex "$ARCH_RE" | not_pkg_owned)
quarantine_files "archives / installers that no package installed (tools hide in these, e.g. /usr/games/pyrdp-master.zip)" "${ARCH[@]}"

mapfile -t SYSSCRIPTS < <(find /usr/share /usr/local /usr/games /opt /var /tmp /dev/shm -xdev \
    \( -path /var/lib -o -path /var/cache -o -path /var/log -o -path /var/www -o -path /var/backups -o -path /var/mail \
       -o -name dist-packages -o -name site-packages -o -name node_modules -o -path "$QUAR" \) -prune -o \
    -type f -regextype posix-extended -iregex '.*\.(py|pl|rb|sh|elf)' -print 2>/dev/null | sort -u | not_pkg_owned \
    | grep -vEi -- "$CP_PROTECT_RE" | grep -vxF -- "$SELF")
quarantine_files "scripts in system folders that no package installed (e.g. /usr/share/zod/kneelB4zod.py)" "${SYSSCRIPTS[@]}"

mapfile -t UNPKG < <(find /usr/bin /usr/sbin /usr/local/bin /usr/local/sbin /usr/games /usr/local/games /opt -xdev -maxdepth 3 \
    -type f -perm /111 2>/dev/null | sort -u | not_pkg_owned | grep -vEi -- "$CP_PROTECT_RE")
quarantine_files "programs that no package installed (hacking tools copied in by hand, renamed netcat, ...)" "${UNPKG[@]}"

{ echo "--- Scripts in home folders (your own scripts are normal; look for hacking tools / backdoors) ---"
  find /home /root -xdev \( -path '*/.cache' -o -path '*/.local/lib' -o -path "$OUT" \) -prune -o -type f \
    -regextype posix-extended -iregex '.*\.(py|pl|rb|sh)' -print 2>/dev/null | grep -vxF -- "$SELF" | head -80 | sed 's/^/   /'
  echo "--- pip-installed Python packages (hacking libraries sometimes hide here) ---"
  ls -1 /usr/local/lib/python3*/dist-packages 2>/dev/null | sed 's/^/   /'
  echo; } >>"$REPORT"

# Files with no owner (deleted-user leftovers) and world-writable files
{ echo "--- Files owned by no user/group (orphaned — often from deleted attackers) ---"
  find / -xdev \( -nouser -o -nogroup \) -not -path '/proc/*' 2>/dev/null | head -60 | sed 's/^/   /'
  echo "--- World-writable files (chmod o-w the ones that shouldn't be) ---"
  find / -xdev -type f -perm -0002 -not -path '/proc/*' -not -path '/sys/*' 2>/dev/null | head -60 | sed 's/^/   /'
  echo "--- World-writable directories WITHOUT sticky bit (should have it: chmod +t) ---"
  find / -xdev -type d -perm -0002 ! -perm -1000 -not -path '/proc/*' -not -path '/sys/*' 2>/dev/null | head -40 | sed 's/^/   /'
  echo "--- All SUID/SGID binaries (compare to a clean system) ---"
  find / -xdev -type f \( -perm -4000 -o -perm -2000 \) -not -path '/proc/*' 2>/dev/null | sed 's/^/   /'
  echo; } >>"$REPORT"

#----------------------- MORE PERSISTENCE SPOTS -------------------------------
section "More persistence spots (APT hooks, systemd drop-ins, udev, ld.so, Python, skel, at jobs)"
build_pkgfiles
persist_check() { # FILE WHY — show it, ask to quarantine
  local f=$1 why=$2
  is_protected "$f" && return 0
  warn "$why: $f"; grep -vE '^[[:space:]]*(#|$)' "$f" 2>/dev/null | head -6 | sed 's/^/        /'
  review "[!] $why: $f"
  if ask_yn "   Quarantine $f?"; then quarantine "$f" && log "Quarantined $f"; fi
  return 0
}
# APT/dpkg hooks run as root on EVERY apt/dpkg command
for f in /etc/apt/apt.conf /etc/apt/apt.conf.d/*; do
  [[ -f $f ]] || continue
  grep -qiE '(Pre|Post)-Invoke|Pre-Install-Pkgs|Post-Invoke-Success' "$f" || continue
  if ! pkg_owned "$f" || grep -qEi -- "$REVSH" "$f" || pkg_file_modified "$f"; then
    persist_check "$f" "APT hook (runs commands as root on every apt run) that no package installed / was modified"
  fi
done
# systemd drop-ins (an override.conf can replace a real service's ExecStart), generators, user units, linger
for f in /etc/systemd/system/*.d/*.conf /run/systemd/system/*.d/*.conf /usr/lib/systemd/system/*.d/*.conf /lib/systemd/system/*.d/*.conf \
         /etc/systemd/user/*.d/*.conf; do
  [[ -f $f && ! -L $f && $f != */snap[.-]* ]] || continue
  pkg_owned "$f" && continue
  grep -qiE '^[[:space:]]*(Exec[A-Za-z]*|Environment(File)?|User)[[:space:]]*=' "$f" || continue
  persist_check "$f" "systemd drop-in override (changes what a service runs / as whom) not from a package"
done
for d in /etc/systemd/system-generators /usr/local/lib/systemd/system-generators /lib/systemd/system-generators /usr/lib/systemd/system-generators \
         /etc/systemd/user-generators /usr/local/lib/systemd/user-generators /usr/lib/systemd/user-generators; do
  for f in "$d"/*; do [[ -f $f ]] && ! pkg_owned "$(readlink -f "$f")" && persist_check "$f" "systemd generator (runs as root at every boot) not from a package"; done
done
for f in /etc/systemd/user/*.service /etc/systemd/user/*.timer /usr/lib/systemd/user/*.service /home/*/.config/systemd/user/*.service \
         /home/*/.config/systemd/user/*.timer /root/.config/systemd/user/*.service /root/.config/systemd/user/*.timer; do
  [[ -f $f && ! -L $f && ${f##*/} != snap.* ]] || continue
  pkg_owned "$f" && continue
  persist_check "$f" "per-user systemd service/timer (runs at login — or always, with linger)"
done
for l in /var/lib/systemd/linger/*; do
  [[ -e $l ]] || continue
  warn "User ${l##*/} has 'linger' on — their own services keep running even when they're logged out"
  ask_yn "   Turn linger off for ${l##*/}?" && loginctl disable-linger "${l##*/}" 2>>"$LOG" && log "Disabled linger for ${l##*/}"
done
run systemctl daemon-reload
# udev rules that RUN a program that no package installed
for f in /etc/udev/rules.d/*.rules /lib/udev/rules.d/*.rules /usr/lib/udev/rules.d/*.rules; do
  [[ -f $f ]] || continue
  pkg_owned "$f" && continue
  bad=""
  while IFS= read -r p; do
    p=${p%% *}; [[ $p == /* ]] || continue
    pkg_owned "$(readlink -f "$p")" || bad+="$p "
  done < <(grep -oE '(RUN|PROGRAM)\+?=[[:space:]]*"[^"]*"' "$f" | sed -E 's/^[^"]*"//; s/"$//')
  grep -qE '(RUN|PROGRAM)\+?=[[:space:]]*"[^/"]*(sh|bash|python|perl|nc) ' "$f" && bad+="(runs a shell/interpreter) "
  [[ -n $bad ]] && persist_check "$f" "udev rule that runs $bad(fires at boot / when a device appears)"
done
# Library search path: an extra /etc/ld.so.conf.d dir lets a fake libc load into every program
LDCH=0
for f in /etc/ld.so.conf /etc/ld.so.conf.d/*; do
  [[ -f $f ]] || continue
  odd=$(grep -vE '^[[:space:]]*(#|$|include[[:space:]])' "$f" | grep -vE '^[[:space:]]*/(usr/)?(local/)?lib(32|64|x32)?(/[A-Za-z0-9_.+-]+)*[[:space:]]*$' | tr '\n' ' ')
  if [[ -n ${odd// /} ]] || ! { pkg_owned "$f" || pkg_owned "$(readlink -f "$f")" || [[ $f == /etc/ld.so.conf ]]; }; then
    [[ -z ${odd// /} ]] && continue        # unpackaged but only normal lib dirs (e.g. alternatives) — fine
    persist_check "$f" "library search path into an odd folder ($odd) — library hijacking"; ((LDCH++))
  fi
done
((LDCH)) && run ldconfig
# Python startup hooks: run inside EVERY python program (root's included)
while IFS= read -r f; do
  pkg_owned "$f" && continue
  if [[ $f == *.pth ]]; then
    grep -qE '^[[:space:]]*import[[:space:]]' "$f" || continue                 # only "import" lines run code
    [[ ${f##*/} == distutils-precedence.pth ]] && grep -q "SETUPTOOLS_USE_DISTUTILS" "$f" && continue   # normal setuptools file
  fi
  persist_check "$f" "Python startup hook (runs inside every Python program)"
done < <(find /usr/lib/python3* /usr/local/lib/python3* /etc/python3* -maxdepth 3 \( -name '*.pth' -o -name 'sitecustomize.py' -o -name 'usercustomize.py' \) -type f 2>/dev/null
         find /home /root -maxdepth 7 -path '*/.local/lib/python*' \( -name '*.pth' -o -name 'usercustomize.py' -o -name 'sitecustomize.py' \) -type f 2>/dev/null)
# /etc/skel is copied into every NEW user's home
for f in /etc/skel/.[!.]* /etc/skel/*; do
  [[ -f $f ]] || continue
  if ! pkg_owned "$f"; then persist_check "$f" "file in /etc/skel not from a package (copied into every new user's home)"
  elif grep -qEi -- "$SUSP" "$f"; then
    warn "/etc/skel file $f contains a suspicious line (copied into every new user):"; grep -nEi -- "$SUSP" "$f" | sed 's/^/        /'
    if ask_yn "   Comment out those lines?"; then backup_file "$f"; sed -i -E "/$(printf '%s' "$SUSP" | sed 's|/|\\/|g')/I s/^/# disabled by CP script: /" "$f"; log "Cleaned $f"; fi
  fi
done
# at jobs and incron (run commands later / when a file changes)
if command -v atq >/dev/null 2>&1; then
  while read -r job _; do
    [[ $job =~ ^[0-9]+$ ]] || continue
    warn "Scheduled 'at' job #$job runs:"; at -c "$job" 2>/dev/null | grep -vE '^[A-Za-z_]+=|^export |^cd |^umask |^#|^$' | tail -5 | sed 's/^/        /'
    ask_yn "   Delete at job #$job?" && atrm "$job" && log "Deleted at job $job"
  done < <(atq 2>/dev/null)
fi
for f in /etc/incron.d/* /var/spool/incron/*; do [[ -f $f ]] && persist_check "$f" "incron job (runs a command whenever a file changes)"; done
# Login access rules and TCP wrappers
{ echo "--- /etc/security/access.conf, /etc/hosts.allow, /etc/hosts.deny (active lines) ---"
  grep -HvsE '^[[:space:]]*(#|$)' /etc/security/access.conf /etc/hosts.allow /etc/hosts.deny | sed 's/^/   /'; echo; } >>"$REPORT"
grep -qsE '^[[:space:]]*[^#].*(spawn|twist)' /etc/hosts.allow /etc/hosts.deny && warn "hosts.allow/hosts.deny has a spawn/twist command (runs a program on every connection) — see REVIEW-ME.txt"
# User-installed packages outside apt (hacking tools hide here)
{ echo "--- Software installed outside apt (pip / npm / gem / cargo / go) ---"
  for d in /usr/local/lib/python3*/dist-packages /home/*/.local/lib/python3*/site-packages /root/.local/lib/python3*/site-packages; do
    [[ -d $d ]] && ls -1 "$d" 2>/dev/null | grep -viE '\.(dist|egg)-info$|^__pycache__$' | sed "s|^|   pip ($d): |"; done
  command -v npm >/dev/null && npm ls -g --depth=0 2>/dev/null | sed 's/^/   npm: /'
  command -v gem >/dev/null && gem list --no-versions 2>/dev/null | sed 's/^/   gem: /' | head -40
  ls -1 /home/*/.cargo/bin /root/.cargo/bin /home/*/go/bin /root/go/bin 2>/dev/null | sed 's/^/   cargo\/go: /'
  echo; } >>"$REPORT"

#------------------------------- APPARMOR -------------------------------------
section "AppArmor (mandatory access control)"
if [[ ${APT_OK:-true} == true ]]; then apt_install apparmor apparmor-utils apparmor-profiles apparmor-profiles-extra; fi
if command -v aa-enforce >/dev/null 2>&1; then
  run systemctl enable --now apparmor
  # Don't force a too-strict profile onto a service the README needs, and don't
  # re-enable profiles Debian deliberately ships disabled.
  AA_SKIP='^$|libreoffice|thunderbird|firefox|chromium|evince|totem|pidgin|irssi|linphone|transmission'   # desktop apps
  $NEED_SSH   && AA_SKIP+='|sshd'
  $NEED_FTP   && AA_SKIP+='|ftpd'
  $NEED_SAMBA && AA_SKIP+='|smbd|nmbd|samba|winbind'
  $NEED_WEB   && AA_SKIP+='|apache|httpd|nginx|php|lighttpd'
  $NEED_MYSQL && AA_SKIP+='|mysql|mariadb'
  $NEED_PGSQL && AA_SKIP+='|postgres'
  $NEED_DNS   && AA_SKIP+='|named|bind'
  $NEED_MAIL  && AA_SKIP+='|dovecot|postfix|exim|sendmail'
  $NEED_PRINT && AA_SKIP+='|cups'
  $NEED_NFS   && AA_SKIP+='|nfs|rpc|mountd'
  enf=0; AA_SKIPPED=()
  for prof in /etc/apparmor.d/*; do
    [[ -f $prof ]] || continue
    b=$(basename "$prof")
    case "$b" in README|*.dpkg-*|*.disabled-by-cp) continue ;; esac
    [[ -e /etc/apparmor.d/disable/$b ]] && continue
    if grep -qEi -- "$AA_SKIP" <<<"$b"; then AA_SKIPPED+=("$b"); continue; fi
    aa-enforce "$prof" >>"$LOG" 2>&1 && ((enf++))
  done
  log "AppArmor enabled; set $enf profile(s) to enforce mode"
  ((${#AA_SKIPPED[@]})) && info "Left as-is (their service is required): ${AA_SKIPPED[*]}"
  { echo "--- AppArmor status ---"; aa-status 2>/dev/null | head -20 | sed 's/^/   /'; echo; } >>"$REPORT"
else warn "AppArmor tools unavailable (offline?) — enable manually: sudo apt install apparmor-utils && sudo systemctl enable --now apparmor"; fi

#---------------------- CIS-STYLE CONFIG HARDENING ----------------------------
section "Extra config hardening (CIS-style)"
run systemctl mask ctrl-alt-del.target
run systemctl mask debug-shell.service
run systemctl daemon-reload
log "Ctrl-Alt-Del reboot and systemd debug-shell disabled"

# Account inactivity: lock accounts 30 days after password expiry
useradd -D -f 30 >>"$LOG" 2>&1
if grep -qE '^INACTIVE=' /etc/default/useradd; then sed -i 's/^INACTIVE=.*/INACTIVE=30/' /etc/default/useradd; else echo 'INACTIVE=30' >>/etc/default/useradd; fi
for u in "${AUTH_ALL[@]}"; do id "$u" &>/dev/null && is_human "$u" && chage --inactive 30 "$u" >>"$LOG" 2>&1; done
log "Inactive-account lock set to 30 days"

# Blacklist uncommon/unused filesystem & protocol modules (attack surface)
mkdir -p /etc/modprobe.d
cat >/etc/modprobe.d/cp-hardening.conf <<'EOF'
install cramfs /bin/true
install freevxfs /bin/true
install jffs2 /bin/true
install hfs /bin/true
install hfsplus /bin/true
install udf /bin/true
install dccp /bin/true
install sctp /bin/true
install rds /bin/true
install tipc /bin/true
EOF
log "Blacklisted unused filesystem/network modules (cramfs, hfs, dccp, sctp, ...)"
if ask_yn "Also disable USB storage (blocks USB flash drives — safe in a contest VM)?"; then
  echo 'install usb-storage /bin/true' >>/etc/modprobe.d/cp-hardening.conf
  log "USB storage module disabled"
fi

# Stricter default umask for interactive shells too (not just login.defs)
echo 'umask 027' >/etc/profile.d/99-cp-umask.sh; chmod 644 /etc/profile.d/99-cp-umask.sh

# passwd / group database integrity (read-only report)
{ echo "--- passwd/group integrity (pwck -r / grpck -r) — investigate anything listed ---"
  pwck -r 2>&1 | sed 's/^/   /'; grpck -r 2>&1 | sed 's/^/   /'; echo; } >>"$REPORT"

{ echo "--- System accounts with a real login shell (should usually be nologin/false) ---"
  awk -F: -v min="$UID_MIN" '$3>0 && $3<min && $7 !~ /(nologin|false|sync)$/ {print "   " $1 "  (uid " $3 ", shell " $7 ")"}' /etc/passwd
  echo; } >>"$REPORT"

#--------------------------- CORE FILE PERMISSIONS ----------------------------
section "Core file permissions"
fix_perm() { local m=$1 own=$2 f=$3; [[ -e $f ]] || return; chown "$own" "$f" 2>/dev/null; chmod "$m" "$f" 2>/dev/null; }
fix_perm 644 root:root  /etc/passwd
fix_perm 644 root:root  /etc/group
fix_perm 640 root:shadow /etc/shadow
fix_perm 640 root:shadow /etc/gshadow
fix_perm 644 root:root  /etc/hosts
fix_perm 644 root:root  /etc/hostname
fix_perm 644 root:root  /etc/os-release
fix_perm 600 root:root  /boot/grub/grub.cfg
fix_perm 600 root:root  /etc/crontab
fix_perm 644 root:root  /etc/fstab
fix_perm 1777 root:root /tmp
fix_perm 1777 root:root /var/tmp
chmod 600 /etc/passwd- /etc/group- 2>/dev/null
chmod 600 /etc/shadow- /etc/gshadow- 2>/dev/null
[[ -f /etc/sudoers ]] && chmod 440 /etc/sudoers 2>/dev/null
[[ -d /etc/cron.d ]] && chmod 700 /etc/cron.d /etc/cron.daily /etc/cron.hourly /etc/cron.weekly /etc/cron.monthly 2>/dev/null
# Home directories shouldn't be world-readable
for d in /home/*; do
  [[ -d $d ]] || continue; u=$(basename "$d")
  id "$u" &>/dev/null && { chmod 750 "$d" 2>/dev/null; chown "$u": "$d" 2>/dev/null; }
done
log "Permissions set on passwd/shadow/group/sudoers/grub/crontab and home directories"
# default umask
if grep -qE '^[[:space:]]*UMASK' /etc/login.defs; then sed -i -E 's/^[[:space:]]*UMASK.*/UMASK\t\t027/' /etc/login.defs; else set_conf /etc/login.defs UMASK 027 $'\t'; fi
grep -qE '^[[:space:]]*session[[:space:]]+optional[[:space:]]+pam_umask\.so' /etc/pam.d/common-session \
  || echo 'session optional pam_umask.so' >>/etc/pam.d/common-session

#---------------------- ADDITIONAL HARDENING (point-earners) ------------------
section "SUID backdoors, weak hashes, rhosts, world-writable"

# 1) SUID/SGID on a shell, interpreter or core tool = instant-root backdoor.
#    Symlinks/alternatives are resolved, so e.g. /usr/bin/awk -> mawk is checked too,
#    and each real file is only handled once (Debian 12 has merged /bin -> /usr/bin).
NEVER_SUID=(
  /bin/bash /usr/bin/bash /bin/sh /bin/dash /usr/bin/dash /bin/zsh /usr/bin/zsh /usr/bin/ksh
  /usr/bin/vi /usr/bin/vim /usr/bin/vim.basic /usr/bin/vim.tiny /bin/nano /usr/bin/nano /usr/bin/emacs
  /usr/bin/less /usr/bin/more /bin/more /usr/bin/man /usr/bin/pico
  /usr/bin/awk /usr/bin/gawk /usr/bin/mawk /usr/bin/sed
  /usr/bin/perl /usr/bin/python2 /usr/bin/python3 /usr/bin/python /usr/bin/ruby /usr/bin/php /usr/bin/node /usr/bin/tclsh
  /usr/bin/find /bin/cp /usr/bin/cp /bin/mv /usr/bin/mv /bin/tar /usr/bin/tar /usr/bin/dd /bin/dd
  /usr/bin/env /usr/bin/xargs /usr/bin/ftp /usr/bin/scp /usr/bin/rsync /usr/bin/ed /usr/bin/ex
  /usr/bin/nmap /usr/bin/tcpdump /usr/bin/ncat /usr/bin/nc /bin/nc /usr/bin/socat
  /usr/bin/wget /usr/bin/curl /usr/bin/base64 /usr/bin/gdb /usr/bin/make /usr/bin/git
  /usr/bin/bzip2 /usr/bin/gzip /usr/bin/zip /usr/bin/xterm /usr/bin/lua5.1 /usr/bin/lua5.2 /usr/bin/lua5.3 /usr/bin/lua5.4
)
declare -A SEEN_SUID=()
stripped=0
for f in "${NEVER_SUID[@]}"; do
  [[ -e $f ]] || continue
  rf=$(readlink -f -- "$f") || continue
  [[ -f $rf && -z ${SEEN_SUID[$rf]:-} ]] || continue
  SEEN_SUID[$rf]=1
  m=$(stat -c '%A' "$rf" 2>/dev/null)
  if [[ $m == ???s* || $m == ??????s* ]]; then
    review "[!] SUID/SGID removed from $rf (was $(stat -c '%a' "$rf"))"
    chmod u-s,g-s "$rf" 2>/dev/null && { warn "Removed SUID/SGID from $rf (setuid shell/tool = root backdoor)"; ((stripped++)); }
  fi
done
((stripped)) && log "Stripped SUID/SGID from $stripped shell/interpreter/tool binary(ies)" || info "No backdoor SUID shells/tools found."
mapfile -t BADSUID < <(find / /home /tmp /var /opt /usr -xdev -type f \( -perm -4000 -o -perm -2000 \) 2>/dev/null | sort -u \
    | not_pkg_owned | grep -vEi -- "$CP_PROTECT_RE")
quarantine_files "SUID/SGID programs that no package installed (a copied root shell is a classic backdoor)" "${BADSUID[@]}"

# Surface any OTHER unexpected SUID/SGID binaries vs. a normal Debian 12 baseline.
BASELINE='^/usr/bin/(sudo|su|passwd|chsh|chfn|chage|gpasswd|newgrp|mount|umount|fusermount3?|pkexec|at|crontab|ssh-agent|expiry|wall|write|bsd-write|dotlockfile|ntfs-3g|vmware-user-suid-wrapper|Xorg)$|^/usr/sbin/(unix_chkpwd|pppd|mount\.nfs|mount\.cifs|exim4|postdrop|postqueue)$|^/usr/lib(exec)?/.*(dbus|polkit|openssh|eject|xorg|Xorg|utempter|camel-lock-helper|chrome-sandbox|chromium|spice|vmware|virtualbox).*|^/bin/(su|mount|umount|ping|fusermount)$'
{ echo "--- Unexpected SUID/SGID binaries (not in the normal Debian 12 set — investigate) ---"
  find / -xdev -type f \( -perm -4000 -o -perm -2000 \) -not -path '/proc/*' 2>/dev/null | grep -vE "$BASELINE" | sed 's/^/   /'
  echo; } >>"$REPORT"

# 2) Weak password hashes: MD5 ($1$) or DES (no $). SHA-256/512, yescrypt, bcrypt are fine.
while IFS=: read -r name hash _; do
  [[ -z $name ]] && continue
  case "$hash" in
    ''|'*'|'!'*|'*'*) continue ;;                       # empty/locked -> handled elsewhere
    \$6\$*|\$5\$*|\$y\$*|\$7\$*|\$2a\$*|\$2b\$*|\$2y\$*|\$gy\$*) continue ;;  # strong
    \$1\$*) wk="MD5" ;;
    *) wk="DES/crypt" ;;
  esac
  if is_human "$name"; then
    if [[ $name == "$MAIN_USER" ]]; then
      warn "YOUR account ($name) uses a weak $wk password hash — run 'passwd' to rehash it."
    else
      echo "$name:$PW" | chpasswd && log "Rehashed weak $wk password for $name"
    fi
  else
    passwd -l "$name" >>"$LOG" 2>&1 && log "Locked system account $name (had a weak $wk hash)"
  fi
done < <(cat /etc/shadow)

# 3) rlogin / rsh trust files = passwordless login. Quarantine them.
mapfile -t TRUSTF < <(find /root /home -maxdepth 3 \( -name .rhosts -o -name .shosts \) -type f 2>/dev/null; \
                      for g in /etc/hosts.equiv /etc/shosts.equiv /etc/ssh/shosts.equiv; do [[ -f $g ]] && echo "$g"; done)
for f in "${TRUSTF[@]}"; do
  [[ -f $f ]] || continue
  backup_file "$f"; mv "$f" "$QUAR/$(echo "$f" | tr / _)" 2>/dev/null \
    && warn "Quarantined trust file $f (allows passwordless rlogin/rsh)"
done
# .netrc (plaintext creds) and .forward (can run commands) — surface only
{ for h in /root /home/*; do
    [[ -f $h/.netrc ]] && echo "   [!] plaintext creds file: $h/.netrc"
    [[ -f $h/.forward ]] && echo "   [!] mail .forward (can pipe to a command): $h/.forward -> $(cat "$h/.forward" 2>/dev/null)"
  done; } >>"$REPORT"

# 4) World-writable dirs need the sticky bit; world-writable files are a risk.
fixed=0
while IFS= read -r d; do [[ -d $d ]] && chmod +t "$d" 2>/dev/null && ((fixed++)); done < <(
  find / -xdev -type d -perm -0002 ! -perm -1000 -not -path '/proc/*' -not -path '/sys/*' 2>/dev/null)
((fixed)) && log "Added sticky bit to $fixed world-writable director(ies)"
mapfile -t WWF < <(find / -xdev -type f -perm -0002 -not -path '/proc/*' -not -path '/sys/*' -not -path '/dev/*' -not -path '/run/*' 2>/dev/null)
if ((${#WWF[@]})); then
  review "--- World-writable files (anyone can modify these) ---"; printf '   %s\n' "${WWF[@]}" >>"$REPORT"; review ""
  if ask_yn "Remove world-write permission from ${#WWF[@]} world-writable file(s)? (recommended)"; then
    for f in "${WWF[@]}"; do chmod o-w "$f" 2>/dev/null; done
    log "Removed world-write from ${#WWF[@]} files"
  fi
fi

# 5) Lock down /root
chmod 700 /root 2>/dev/null; chown root:root /root 2>/dev/null
log "/root restricted to root (700)"

#----------------------------- BROWSER POLICY ---------------------------------
json_ok() { command -v python3 >/dev/null || return 0; python3 -c 'import json,sys;json.load(sys.stdin)' 2>/dev/null; }

section "Firefox ESR security policy"
# Enterprise policy: telemetry off, tracking protection on, no password saving.
read -r -d '' FF_POLICY <<'JSON'
{
  "policies": {
    "DisableTelemetry": true,
    "DisableFirefoxStudies": true,
    "EnableTrackingProtection": { "Value": true, "Locked": true, "Cryptomining": true, "Fingerprinting": true },
    "OfferToSaveLogins": false,
    "PasswordManagerEnabled": false,
    "DisablePocket": true,
    "DontCheckDefaultBrowser": true,
    "SanitizeOnShutdown": { "Cache": true },
    "AppAutoUpdate": true,
    "ExtensionUpdate": true,
    "SearchSuggestEnabled": false,
    "PopupBlocking": { "Default": true, "Locked": true },
    "Preferences": {
      "browser.safebrowsing.malware.enabled": { "Value": true, "Status": "locked" },
      "browser.safebrowsing.phishing.enabled": { "Value": true, "Status": "locked" },
      "browser.safebrowsing.downloads.enabled": { "Value": true, "Status": "locked" },
      "browser.safebrowsing.downloads.remote.block_potentially_unwanted": { "Value": true, "Status": "locked" },
      "browser.safebrowsing.downloads.remote.block_uncommon": { "Value": true, "Status": "locked" },
      "dom.disable_open_during_load": { "Value": true, "Status": "locked" },
      "xpinstall.whitelist.required": { "Value": true, "Status": "locked" }
    }
  }
}
JSON
if is_installed firefox-esr || is_installed firefox || [[ -d /usr/lib/firefox-esr || -d /usr/lib/firefox ]]; then
  if printf '%s' "$FF_POLICY" | json_ok; then
    # Debian's firefox-esr reliably reads its own distribution/ dir; /etc/firefox/policies is
    # also written for any other Firefox build.
    FFW=()
    for d in /usr/lib/firefox-esr/distribution /usr/lib/firefox/distribution /etc/firefox/policies; do
      case $d in /usr/lib/*) [[ -d ${d%/distribution} ]] || continue ;; esac
      mkdir -p "$d"; backup_file "$d/policies.json"
      printf '%s\n' "$FF_POLICY" >"$d/policies.json"; chmod 644 "$d/policies.json"; FFW+=("$d")
    done
    log "Firefox hardening policy installed in ${FFW[*]} (telemetry off, tracking protection on, no saved passwords)"
    review "Firefox: open about:policies — the policy should show as Active (restart Firefox first)."
  else warn "Firefox policy JSON failed to validate — not installed."; fi
else info "Firefox not installed — skipping browser policy."; fi

# Per-profile prefs too (the in-browser Settings > Privacy & Security toggles). Insecure
# user_pref lines an attacker planted are removed from prefs.js AND user.js.
FF_PREFS=(
  "browser.safebrowsing.malware.enabled true" "browser.safebrowsing.phishing.enabled true"
  "browser.safebrowsing.downloads.enabled true"
  "browser.safebrowsing.downloads.remote.block_potentially_unwanted true"
  "browser.safebrowsing.downloads.remote.block_uncommon true"
  "dom.disable_open_during_load true" "xpinstall.whitelist.required true"
  "signon.rememberSignons false" "privacy.donottrackheader.enabled true" "privacy.trackingprotection.enabled true"
  "datareporting.healthreport.uploadEnabled false" "toolkit.telemetry.enabled false"
)
nprof=0
for pj in /home/*/.mozilla/firefox/*/prefs.js /root/.mozilla/firefox/*/prefs.js; do
  [[ -f $pj ]] || continue
  pd=$(dirname "$pj"); owner=$(stat -c %U "$pd"); ujs="$pd/user.js"
  pgrep -u "$owner" -x 'firefox-esr|firefox' >/dev/null 2>&1 \
    && warn "Firefox is open for $owner — close it (it rewrites prefs.js on exit); user.js still applies at next start."
  backup_file "$pj" "$ujs"; touch "$ujs"
  for kv in "${FF_PREFS[@]}"; do
    k=${kv% *}; v=${kv##* }; kre=${k//./\\.}
    sed -i -E "/user_pref\(\"${kre}\",/d" "$pj" "$ujs"
    printf 'user_pref("%s", %s);\n' "$k" "$v" | tee -a "$pj" >>"$ujs"
  done
  chown "$owner": "$pj" "$ujs" 2>/dev/null; ((nprof++))
done
((nprof)) && log "Firefox: safe browsing, pop-up blocking, add-on install warnings, no saved passwords set in $nprof profile(s)"

# Chromium / Chrome enterprise policy (the README's browser is often Chromium):
# safe browsing on, pop-ups & dangerous downloads blocked, no password/autofill saving.
if is_installed chromium || is_installed google-chrome-stable || [[ -d /etc/chromium || -d /etc/opt/chrome ]]; then
  read -r -d '' CHROME_POLICY <<'JSON'
{
  "SafeBrowsingProtectionLevel": 2,
  "SafeBrowsingEnabled": true,
  "PasswordManagerEnabled": false,
  "AutofillAddressEnabled": false,
  "AutofillCreditCardEnabled": false,
  "MetricsReportingEnabled": false,
  "BlockThirdPartyCookies": true,
  "DefaultPopupsSetting": 2,
  "DownloadRestrictions": 1,
  "DefaultGeolocationSetting": 2,
  "DefaultNotificationsSetting": 2,
  "DnsOverHttpsMode": "automatic",
  "ComponentUpdatesEnabled": true,
  "BackgroundModeEnabled": false
}
JSON
  if printf '%s' "$CHROME_POLICY" | json_ok; then
    wrote=0
    for d in /etc/chromium/policies/managed /etc/opt/chrome/policies/managed; do
      mkdir -p "$d" 2>/dev/null || continue
      printf '%s\n' "$CHROME_POLICY" >"$d/cp-hardening.json"; chmod 644 "$d/cp-hardening.json"; ((wrote++))
    done
    log "Chromium/Chrome hardening policy installed ($wrote location(s): safe browsing, pop-up & dangerous-download blocking, no saved passwords)"
    review "Chromium: open chrome://policy to confirm the policy loaded."
  else warn "Chromium policy JSON failed to validate — not installed."; fi
else info "Chromium/Chrome not installed — skipping."; fi

CHROME_PY='
import json, sys
p = sys.argv[1]
with open(p) as fh: d = json.load(fh)
def put(path, val):
    cur = d
    for k in path[:-1]:
        if not isinstance(cur.get(k), dict): cur[k] = {}
        cur = cur[k]
    cur[path[-1]] = val
put(["safebrowsing", "enabled"], True)                  # block dangerous sites/downloads
put(["safebrowsing", "enhanced"], True)                 # "Enhanced protection"
put(["profile", "default_content_setting_values", "popups"], 2)   # block pop-ups
put(["profile", "password_manager_enabled"], False)
put(["credentials_enable_service"], False)
put(["autofill", "profile_enabled"], False)
put(["autofill", "credit_card_enabled"], False)
with open(p + ".cptmp", "w") as fh: json.dump(d, fh)
'
if command -v python3 >/dev/null; then
  for pf in /home/*/.config/chromium/*/Preferences /home/*/.config/google-chrome/*/Preferences /root/.config/chromium/*/Preferences; do
    [[ -f $pf ]] || continue
    owner=$(stat -c %U "$pf")
    if pgrep -u "$owner" -x 'chromium|chrome' >/dev/null 2>&1; then
      warn "Chromium is open for $owner — close it and set Settings > Privacy and security by hand (the policy still applies)."; continue; fi
    backup_file "$pf"
    if python3 -c "$CHROME_PY" "$pf" 2>>"$LOG" && [[ -s $pf.cptmp ]]; then
      cat "$pf.cptmp" >"$pf"; log "Chromium profile settings hardened: $pf"
    else warn "Couldn't update $pf (not valid JSON?) — set Settings > Privacy and security by hand."; fi
    rm -f "$pf.cptmp"
  done
fi

#---------------------------- GNOME DESKTOP SETTINGS --------------------------
section "GNOME desktop settings (screen lock, automatic updates, autorun)"
if command -v dconf >/dev/null 2>&1; then
  mkdir -p /etc/dconf/profile /etc/dconf/db/local.d/locks
  DP=/etc/dconf/profile/user
  if [[ ! -f $DP ]]; then printf 'user-db:user\nsystem-db:local\n' >"$DP"
  elif ! grep -qx 'system-db:local' "$DP"; then backup_file "$DP"; echo 'system-db:local' >>"$DP"; fi
  cat >/etc/dconf/db/local.d/00-cp-hardening <<'EOF'
[org/gnome/desktop/screensaver]
lock-enabled=true
lock-delay=uint32 0
idle-activation-enabled=true

[org/gnome/desktop/session]
idle-delay=uint32 900

[org/gnome/desktop/media-handling]
automount-open=false
autorun-never=true

[org/gnome/software]
allow-updates=true
download-updates=true
download-updates-notify=true
EOF
  cat >/etc/dconf/db/local.d/locks/00-cp-hardening <<'EOF'
/org/gnome/desktop/screensaver/lock-enabled
/org/gnome/desktop/screensaver/lock-delay
/org/gnome/desktop/session/idle-delay
/org/gnome/desktop/media-handling/autorun-never
/org/gnome/software/download-updates
EOF
  if dconf update >>"$LOG" 2>&1; then log "GNOME: screen locks after 15 min idle, autorun off, GNOME Software automatic updates on (locked)"
  else warn "'dconf update' failed — GNOME desktop defaults not applied"; fi
else info "dconf not installed (not a GNOME desktop?) — skipping GNOME settings."; fi

#------------------------------ AUDITING TOOLS --------------------------------
section "Security auditing tools"
if [[ ${APT_OK:-true} == true ]]; then
  if apt_install auditd; then
    apt_install audispd-plugins >/dev/null 2>&1
    run systemctl enable --now auditd; log "auditd installed & enabled"
  fi
  if apt_install aide aide-common; then
    log "AIDE (file integrity monitor) installed — initialise later with: sudo aideinit (slow)"
    review "[!] Optional: run 'sudo aideinit' to build the AIDE integrity database (takes several minutes)."
  fi
fi
unit_exists acct && run systemctl enable --now acct

# Watch rules for files attackers tamper with. Written AFTER auditd is installed, and only
# for paths that exist: one missing path makes auditctl stop loading the rest. (Debian 12
# logs to the journal by default, so /var/log/auth.log often doesn't exist.)
if [[ -d /etc/audit/rules.d ]]; then
  AUDF=/etc/audit/rules.d/cp-hardening.rules
  : >"$AUDF"
  for spec in "/etc/passwd identity" "/etc/shadow identity" "/etc/group identity" "/etc/gshadow identity" \
              "/etc/sudoers scope" "/etc/sudoers.d/ scope" "/etc/ssh/sshd_config sshd" "/var/log/auth.log authlog" \
              "/etc/pam.d/ pam" "/etc/crontab cron" "/etc/cron.d/ cron"; do
    p=${spec% *}; k=${spec##* }
    [[ -e $p ]] && echo "-w $p -p wa -k $k" >>"$AUDF"
  done
  chmod 640 "$AUDF"
  if command -v augenrules >/dev/null && augenrules --load >>"$LOG" 2>&1; then
    log "auditd watch rules loaded for passwd/shadow/sudoers/sshd/pam/cron"
  else warn "auditd rules written to $AUDF but didn't load (immutable '-e 2' rules? reboot to apply)"; fi
fi

#---------------------------- AUTOMATIC UPDATES -------------------------------
# The knobs a scoring engine reads: APT::Periodic counters, unattended-upgrades'
# security origins, and the systemd timers that actually run it.
section "Automatic updates (security + daily checks)"
if [[ ${APT_OK:-true} == true ]]; then
  apt_install unattended-upgrades     # (not apt-listchanges: it makes later manual apt runs stop in a pager)
fi

# 1) APT::Periodic. 20auto-upgrades is the standard file; 10periodic is kept in sync if present.
write_periodic() {
  cat >"$1" <<'EOF'
APT::Periodic::Enable "1";
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Download-Upgradeable-Packages "1";
APT::Periodic::Unattended-Upgrade "1";
APT::Periodic::AutocleanInterval "7";
APT::Periodic::Verbose "1";
EOF
  chmod 644 "$1"
}
backup_file /etc/apt/apt.conf.d/20auto-upgrades /etc/apt/apt.conf.d/10periodic
write_periodic /etc/apt/apt.conf.d/20auto-upgrades
write_periodic /etc/apt/apt.conf.d/10periodic
log "APT::Periodic set: update lists daily, download upgrades, run unattended-upgrade, autoclean weekly"

# 2) Debian's 50unattended-upgrades uses Origins-Pattern. Re-activate the security,
#    point-release and -updates lines (an attacker may have commented them out).
U50=/etc/apt/apt.conf.d/50unattended-upgrades
if [[ -f $U50 ]]; then
  backup_file "$U50"
  sed -i -E 's@^[[:space:]]*//[[:space:]]*("origin=Debian,codename=\$\{distro_codename\}(-security|-updates)?(,label=Debian(-Security)?)?";)@        \1@' "$U50"
  # NEVER auto-install proposed-updates or backports — re-comment if someone enabled them
  sed -i -E 's@^([[:space:]]*)("origin=Debian,codename=\$\{distro_codename\}-proposed-updates";)@\1// \2@' "$U50"
  sed -i -E 's@^([[:space:]]*)("o=Debian Backports,[^"]*";)@\1// \2@' "$U50"
  log "unattended-upgrades: Debian security + updates origins enabled (proposed-updates/backports left off)"
else
  warn "50unattended-upgrades not found — relying on the drop-in below for origins."
fi

# 3) Safety drop-in. Critically: NO automatic reboot and NO autoremove during the round.
cat >/etc/apt/apt.conf.d/52cyberpatriot-unattended <<'EOF'
// Added by CyberPatriot hardening script — safety overrides for unattended-upgrades.
Unattended-Upgrade::Automatic-Reboot "false";
Unattended-Upgrade::Automatic-Reboot-WithUsers "false";
Unattended-Upgrade::Remove-Unused-Dependencies "false";
Unattended-Upgrade::Remove-New-Unused-Dependencies "false";
Unattended-Upgrade::Remove-Unused-Kernel-Packages "false";
Unattended-Upgrade::MinimalSteps "true";
Unattended-Upgrade::InstallOnShutdown "false";
Unattended-Upgrade::Mail "";
Unattended-Upgrade::SyslogEnable "true";
// If 50unattended-upgrades is missing or was gutted, these keep Debian security updates on:
Unattended-Upgrade::Origins-Pattern {
        "origin=Debian,codename=${distro_codename},label=Debian-Security";
        "origin=Debian,codename=${distro_codename}-security,label=Debian-Security";
};
EOF
chmod 644 /etc/apt/apt.conf.d/52cyberpatriot-unattended
log "Safety overrides set: no auto-reboot, no auto-remove (protects the desktop)"

# 4) Make sure the machinery that RUNS all this is enabled (an attacker may have masked it)
for t in apt-daily.timer apt-daily-upgrade.timer; do
  systemctl unmask "$t" >>"$LOG" 2>&1
  systemctl enable --now "$t" >>"$LOG" 2>&1
done
systemctl unmask unattended-upgrades.service >>"$LOG" 2>&1
run systemctl enable --now unattended-upgrades
log "apt-daily + apt-daily-upgrade timers unmasked and enabled; unattended-upgrades service on"

# 5) Validate the config parses, and dry-run the updater if we can.
if apt-config dump >/dev/null 2>>"$LOG"; then
  info "APT auto-update config parses cleanly."
else
  warn "An APT config file has a syntax error — run 'sudo apt-config dump' to find it."
fi
if command -v unattended-upgrade >/dev/null 2>&1 && [[ ${APT_OK:-true} == true ]]; then
  wait_for_apt
  if unattended-upgrade --dry-run >>"$LOG" 2>&1; then info "unattended-upgrade --dry-run succeeded."
  else warn "unattended-upgrade --dry-run reported a problem (see log) — check origins/network."; fi
fi
{ echo "--- Automatic-update settings in effect ---"
  apt-config dump 2>/dev/null | grep -iE 'APT::Periodic|Unattended-Upgrade::(Origins-Pattern|Allowed-Origins|Automatic-Reboot|Remove-Unused)' | sed 's/^/   /'
  echo "   Timers:"; systemctl is-enabled apt-daily.timer apt-daily-upgrade.timer unattended-upgrades.service 2>/dev/null | sed 's/^/     /'
  echo; } >>"$REPORT"
log "Daily update checks + automatic security upgrades fully configured"

#-------------------------------- UPDATES -------------------------------------
if [[ $UPDATE_MODE != s && ${APT_OK:-true} == true ]]; then
  section "Installing updates (this can take a while)"
  wait_for_apt; apt-get update -q >>"$LOG" 2>&1
  if [[ $UPDATE_MODE == f ]]; then
    echo "   Full upgrade running... (watch progress in another terminal: tail -f '$LOG')"
    wait_for_apt; apt-get upgrade "${APT_OPTS[@]}" >>"$LOG" 2>&1
    wait_for_apt; apt-get "${APT_OPTS[@]}" --with-new-pkgs upgrade >>"$LOG" 2>&1
    DU_RM=$(apt-get -s dist-upgrade 2>/dev/null | awk '/^Remv /{print $2}' | tr '\n' ' ')
    if [[ -n ${DU_RM// /} ]]; then
      warn "Skipped 'apt-get dist-upgrade': it would REMOVE these packages: $DU_RM— run it yourself only if that's OK"
    else wait_for_apt; apt-get dist-upgrade "${APT_OPTS[@]}" >>"$LOG" 2>&1; fi
    run dpkg --configure -a
    log "Full system upgrade complete (Debian $CODENAME point-release + security updates)"
  else
    CRIT=(bash sudo openssl libssl3 openssh-server openssh-client libpam-modules libpam-runtime libpam0g
          linux-image-amd64 firefox-esr chromium apache2 nginx nginx-core vsftpd samba bind9 libc6 dpkg apt
          mariadb-server postgresql exim4-daemon-light postfix systemd tar gzip wget curl sysstat)
    TO_UP=(); for p in "${CRIT[@]}"; do is_installed "$p" && TO_UP+=("$p"); done
    ((${#TO_UP[@]})) && { wait_for_apt; apt-get install "${APT_OPTS[@]}" --only-upgrade "${TO_UP[@]}" >>"$LOG" 2>&1; }
    log "Critical packages upgraded: ${TO_UP[*]}"
  fi
  review "Note: a kernel update only takes effect after a reboot."
fi

# Verify Shellshock is already patched (don't "test" by running the exploit)
if command -v dpkg >/dev/null; then
  bv=$(dpkg-query -W -f='${Version}' bash 2>/dev/null)
  info "bash version: $bv (Shellshock was fixed long before Debian 12)"
fi

#------------------------- MALWARE & INTEGRITY SCANS --------------------------
section "Malware & integrity scanners"
# These find planted backdoors/trojaned binaries. They only REPORT (never auto-delete).
if [[ ${APT_OK:-true} != true ]]; then
  warn "No working APT/internet — skipping scanner installs. Run them later once online."
else
  SCAN_SUMMARY=()

  # debsums: find package files that were modified after install (trojaned binaries)
  if apt_install debsums; then
    echo "   Checking system binaries against package checksums (debsums)..."
    changed=$(debsums -s 2>&1 | grep -vE 'no md5sums|^$' )
    { echo "--- debsums: MODIFIED or MISSING packaged files (a changed /usr/bin/* is a red flag) ---"
      [[ -n $changed ]] && sed 's/^/   /' <<<"$changed" || echo "   (none reported)"; echo; } >>"$REPORT"
    [[ -n $changed ]] && { warn "debsums found modified/missing system files — check REVIEW-ME.txt"; SCAN_SUMMARY+=("debsums: FLAGGED files"); } || SCAN_SUMMARY+=("debsums: clean")
  fi

  # chkrootkit
  if apt_install chkrootkit; then
    echo "   Running chkrootkit..."
    ck=$(chkrootkit 2>/dev/null | grep -iE 'INFECTED|vulnerable|suspicious' | grep -vi 'not infected')
    { echo "--- chkrootkit hits (INFECTED/suspicious) ---"; [[ -n $ck ]] && sed 's/^/   /' <<<"$ck" || echo "   (none)"; echo; } >>"$REPORT"
    [[ -n $ck ]] && { warn "chkrootkit reported possible infection — check REVIEW-ME.txt"; SCAN_SUMMARY+=("chkrootkit: HITS"); } || SCAN_SUMMARY+=("chkrootkit: clean")
  fi

  # rkhunter
  if apt_install rkhunter; then
    echo "   Running rkhunter (this takes a minute)..."
    sed -i 's/^UPDATE_MIRRORS=.*/UPDATE_MIRRORS=1/; s/^MIRRORS_MODE=.*/MIRRORS_MODE=0/; s/^WEB_CMD=.*/WEB_CMD=""/' /etc/rkhunter.conf 2>/dev/null
    set_conf /etc/rkhunter.conf PKGMGR DPKG "="     # file checks use dpkg's md5sums, so --propupd can't bless a trojan
    run rkhunter --update; run rkhunter --propupd
    rkhunter --check --sk --nocolors >>"$LOG" 2>&1
    rk=$(grep -iE 'Warning' /var/log/rkhunter.log 2>/dev/null | sort -u)
    { echo "--- rkhunter warnings (some are benign; investigate hidden files/ports/procs) ---"
      [[ -n $rk ]] && sed 's/^/   /' <<<"$rk" | head -60 || echo "   (none)"; echo; } >>"$REPORT"
    [[ -n $rk ]] && SCAN_SUMMARY+=("rkhunter: warnings (review)") || SCAN_SUMMARY+=("rkhunter: clean")
  fi

  # ClamAV: update signatures then scan the places malware hides.
  # It loads ~1.5 GB of signatures into RAM — on a small VM that can freeze the desktop or get
  # GNOME killed, so it only runs when there's enough free memory.
  if apt_install clamav clamav-freshclam; then
    memkb=$(awk '/^MemAvailable:/{print $2}' /proc/meminfo)
    if (( ${memkb:-0} < 1600000 )); then
      warn "ClamAV scan skipped: only $(( ${memkb:-0} / 1024 )) MB RAM free (it needs ~1.5 GB). Later, when idle: sudo clamscan -ri /home /tmp /opt"
      SCAN_SUMMARY+=("ClamAV: skipped (low RAM)")
    else
      echo "   Updating ClamAV signatures (freshclam)..."
      run systemctl stop clamav-freshclam
      freshclam >>"$LOG" 2>&1 || info "freshclam didn't fully update (rate-limited/offline?) — using the signatures already present"
      if compgen -G '/var/lib/clamav/*.c[vl]d' >/dev/null; then
        echo "   Scanning (this can take several minutes)..."
        SCANLOG="$LOGDIR/clamav-scan.txt"
        nice -n 10 clamscan -ri --max-filesize=200M --max-scansize=400M \
          --exclude-dir='^/proc' --exclude-dir='^/sys' --exclude-dir='^/dev' --exclude-dir='^/run' \
          /home /root /tmp /var/tmp /var/www /srv /opt /usr/local /etc >"$SCANLOG" 2>>"$LOG"
        infected=$(awk -F': ' '/Infected files:/{print $2}' "$SCANLOG")
        { echo "--- ClamAV results (full log: $SCANLOG) ---"
          grep -E 'FOUND$' "$SCANLOG" | sed 's/^/   /'; echo "   Infected files: ${infected:-0}"; echo; } >>"$REPORT"
        if [[ ${infected:-0} =~ ^[0-9]+$ ]] && (( infected > 0 )); then warn "ClamAV found ${infected} infected file(s) — listed in REVIEW-ME.txt"; SCAN_SUMMARY+=("ClamAV: ${infected} infected"); else SCAN_SUMMARY+=("ClamAV: clean"); fi
      else
        warn "No ClamAV virus signatures could be downloaded (offline?) — ClamAV scan skipped."
      fi
      run systemctl start clamav-freshclam
    fi
  fi

  ((${#SCAN_SUMMARY[@]})) && log "Scan summary: ${SCAN_SUMMARY[*]}"
fi

# A tool's "Recommends" can pull Debian's default mail server (Exim) back in — remove it again.
if ! $NEED_MAIL && [[ -n $(installed_matching 'exim4-daemon-*' postfix sendmail-bin dovecot-core) ]]; then
  info "A mail server was re-installed as a dependency — removing it again."
  purge_mail_servers
fi
pin_orphans

#------------------------------- INVENTORIES ----------------------------------
section "System inventories (for manual comparison)"
dpkg -l >"$LOGDIR/packages.txt" 2>/dev/null
apt-mark showmanual >"$LOGDIR/manual-packages.txt" 2>/dev/null
( ss -tulpn 2>/dev/null || netstat -tulpn 2>/dev/null ) >"$LOGDIR/listening-ports.txt"
systemctl list-unit-files --state=enabled >"$LOGDIR/enabled-services.txt" 2>/dev/null
ps auxww >"$LOGDIR/processes.txt" 2>/dev/null
cp -a /etc/passwd /etc/group "$LOGDIR/" 2>/dev/null
awk -F: '($2!="*"&&$2!="!"&&$2!~/^!/){print $1}' /etc/shadow >"$LOGDIR/accounts-with-passwords.txt" 2>/dev/null
last -20 >"$LOGDIR/recent-logins.txt" 2>/dev/null
lastlog >"$LOGDIR/lastlog.txt" 2>/dev/null
log "Inventories written to $LOGDIR"

#-------------------------------- FINAL CHECKS --------------------------------
section "Attack, tunneling and crypto-mining tool files"
TOOL_NAMES='xmrig|xmr-stak|minerd|cpuminer|chisel|ngrok|frpc|frps|ligolo|ligolo-ng|linpeas|winpeas|les|linux-exploit-suggester[0-9]*|pspy|pspy32|pspy64|pwncat|pwncat-cs|rustscan|gobuster|feroxbuster|ffuf|dirsearch|mimikatz|lazagne|sliver-server|sliver-client|msfvenom|msfconsole|meterpreter|weevely|revshell|reverse[-_]?shell|php-reverse-shell|kerbrute|bloodhound|sharphound|nc\.exe|ncat\.exe|socat\.exe'
mapfile -t TOOLS < <(find /home /root /tmp /var/tmp /dev/shm /opt /srv /usr/local /var/www -xdev -type f -regextype posix-extended \
  -iregex ".*/(${TOOL_NAMES})(\.(sh|py|pl|rb|php|exe|elf|bin|jar|ps1|zip|tar|gz|tgz))*" 2>/dev/null | while IFS= read -r f; do pkg_owned "$f" || printf '%s\n' "$f"; done)
quarantine_files "known attack / privilege-escalation / tunneling / crypto-mining tools" "${TOOLS[@]}"

#----------------------- LOGGING, TIME, MOUNTS, BOOT --------------------------
section "Logging, time sync, /dev/shm and boot settings"
# Logging must be on and kept (attackers stop/mask rsyslog and journald)
JD=/etc/systemd/journald.conf.d/99-cp.conf; mkdir -p "${JD%/*}"
printf '[Journal]\nStorage=persistent\nCompress=yes\n' >"$JD"
run systemctl restart systemd-journald
for s in rsyslog systemd-journald; do
  unit_exists "$s" || continue
  systemctl unmask "$s" >>"$LOG" 2>&1; systemctl enable "$s" >>"$LOG" 2>&1; systemctl start "$s" >>"$LOG" 2>&1
  systemctl is-active --quiet "$s" || warn "$s is not running — check: systemctl status $s"
done
log "Logging: journald keeps logs across reboots; rsyslog enabled"
[[ -d /var/log ]] && find /var/log -xdev -type f -perm -0002 -exec chmod o-w {} + 2>/dev/null
# Time sync (and not pointed at an attacker's server)
if unit_exists systemd-timesyncd; then
  systemctl unmask systemd-timesyncd >>"$LOG" 2>&1; run systemctl enable --now systemd-timesyncd; run timedatectl set-ntp true
  grep -hsE '^[[:space:]]*(NTP|FallbackNTP)=' /etc/systemd/timesyncd.conf /etc/systemd/timesyncd.conf.d/*.conf | sed 's/^/   timesyncd: /' >>"$REPORT"
  log "Time sync (systemd-timesyncd) enabled"
elif unit_exists chrony; then run systemctl enable --now chrony; log "Time sync (chrony) enabled"
  grep -hsE '^[[:space:]]*(server|pool)[[:space:]]' /etc/chrony/chrony.conf /etc/chrony/sources.d/* | sed 's/^/   chrony: /' >>"$REPORT"
else review "[!] No time-sync service found — consider: apt install systemd-timesyncd"; fi
# /dev/shm: no programs or device files (safe; /tmp is only reported, noexec there can break apt)
if [[ -f /etc/fstab ]] && ! grep -qE '^[^#]*[[:space:]]/dev/shm[[:space:]]' /etc/fstab; then
  backup_file /etc/fstab; echo 'tmpfs   /dev/shm   tmpfs   defaults,nodev,nosuid,noexec   0 0' >>/etc/fstab
fi
mount -o remount,nodev,nosuid,noexec /dev/shm 2>>"$LOG" && log "/dev/shm mounted nodev,nosuid,noexec"
{ echo "--- Mount options for /tmp, /var/tmp, /dev/shm ---"; findmnt -no TARGET,OPTIONS /tmp /var/tmp /dev/shm 2>/dev/null | sed 's/^/   /'; echo; } >>"$REPORT"
# Boot: kernel command line switches that turn security off
if [[ -f /etc/default/grub ]]; then
  BADK='(^|[[:space:]"])(apparmor=0|security=none|selinux=0|nokaslr|init=[^[:space:]"]+|single|rescue|systemd\.unit=(rescue|emergency)[^[:space:]"]*|mitigations=off|nopti|module\.sig_enforce=0|lockdown=none)([[:space:]"]|$)'
  if grep -qE "^[[:space:]]*GRUB_CMDLINE_LINUX(_DEFAULT)?=.*$BADK" /etc/default/grub; then
    warn "The kernel command line turns security features off:"; grep -nE '^[[:space:]]*GRUB_CMDLINE_LINUX' /etc/default/grub | sed 's/^/        /'
    if ask_yn "   Remove those options and run update-grub?"; then
      backup_file /etc/default/grub
      for o in 'apparmor=0' 'security=none' 'selinux=0' 'nokaslr' 'init=[^[:space:]"]+' 'single' 'rescue' 'systemd\.unit=(rescue|emergency)[^[:space:]"]*' 'mitigations=off' 'nopti' 'module\.sig_enforce=0' 'lockdown=none'; do
        sed -i -E "/^[[:space:]]*GRUB_CMDLINE_LINUX/ s/(^|[[:space:]\"])$o([[:space:]\"]|$)/\\1\\2/g" /etc/default/grub
      done
      command -v update-grub >/dev/null && run update-grub && log "Removed security-disabling kernel options and rebuilt the boot menu (applies after reboot)"
    fi
  fi
  grep -sE 'GRUB_CMDLINE|GRUB_TIMEOUT|GRUB_DISABLE_RECOVERY' /etc/default/grub /etc/default/grub.d/*.cfg | sed 's/^/   grub: /' >>"$REPORT"
fi
[[ -r /proc/cmdline ]] && echo "   running kernel cmdline: $(cat /proc/cmdline)" >>"$REPORT"

# Forensics helpers: network state and recently changed system files
{ echo "--- Listening ports (ss -tulnp) ---"; ss -tulnp 2>/dev/null | sed 's/^/   /'
  echo "--- Open network files (lsof -i -n -P) ---"; command -v lsof >/dev/null && lsof -i -n -P 2>/dev/null | sed 's/^/   /' | head -80
  echo "--- Running services (systemctl list-units --type=service --state=running) ---"
  systemctl list-units --type=service --state=running --no-pager --no-legend 2>/dev/null | sed 's/^/   /'
  echo "--- service --status-all ---"; command -v service >/dev/null && service --status-all 2>/dev/null | sed 's/^/   /'
  echo "--- Display manager: $(cat /etc/X11/default-display-manager 2>/dev/null || echo unknown) ---"
  echo "--- Installed packages (apt list --installed: name / version) ---"; dpkg-query -W -f='   ${Package} ${Version}\n' 2>/dev/null | head -2500
  echo; } >>"$REPORT"
{ echo "--- Network: routes / neighbours / interfaces ---"; ip route 2>/dev/null | sed 's/^/   /'; ip neigh 2>/dev/null | sed 's/^/   /'
  ip -brief addr 2>/dev/null | sed 's/^/   /'
  echo "--- Files in /etc /usr/bin /usr/sbin /usr/local changed in the last 30 days (before this script) ---"
  find /etc /usr/bin /usr/sbin /usr/local /usr/lib/systemd /lib/systemd -xdev -type f -mtime -30 ! -newer "$BACKUP/.start-marker" 2>/dev/null \
    | grep -vE '^/etc/(ld\.so\.cache|mtab|adjtime)$' | head -150 | sed 's/^/   /'
  echo; } >>"$REPORT"
section "Final sanity checks"
PROBLEMS=0
# A libpam-runtime update during the upgrade re-runs pam-auth-update, which rewrites the
# common-* files (nullok back in, our history/strength options gone) — put them back.
CA=/etc/pam.d/common-auth; CPW=/etc/pam.d/common-password
if [[ -n $(getent shadow "$MAIN_USER" | cut -d: -f2) ]] && grep -qE '^[^#]*pam_unix\.so.*nullok' "$CA"; then
  sed -i -E '/^[[:space:]]*#/!s/[[:space:]]+nullok(_secure)?([[:space:]]|$)/\2/g' "$CA" && log "Removed 'nullok' again (an update had put it back)"
fi
if ${HAVE_PWHIST:-false} && ! grep -q pam_pwhistory "$CPW"; then
  insert_before_first "$CPW" '^[[:space:]]*password[[:space:]].*pam_unix\.so' "password	requisite	pam_pwhistory.so remember=5 enforce_for_root use_authtok"
  log "Re-added password history (an update had removed it)"
fi
grep -qE '^[[:space:]]*password[[:space:]].*pam_unix\.so.*remember=' "$CPW" || sed -i -E '/^[[:space:]]*password[[:space:]].*pam_unix\.so/{/remember=/!s/$/ remember=5/; /minlen=/!s/$/ minlen=12/}' "$CPW"
command -v sudo >/dev/null || { warn "sudo is NOT installed — don't log out of your root shell until it is: apt install sudo"; ((PROBLEMS++)); }
id "$MAIN_USER" | grep -qw sudo || { warn "YOU ($MAIN_USER) are not in the sudo group! Fix NOW in your root terminal: usermod -aG sudo $MAIN_USER"; ((PROBLEMS++)); }
if command -v sudo >/dev/null && ! sudo -l -U "$MAIN_USER" 2>/dev/null | grep -qE "$SUDO_ALL_RE"; then
  warn "sudo does NOT give $MAIN_USER full admin rights — fix /etc/sudoers (visudo) before you log out!"; ((PROBLEMS++)); fi
[[ -f /boot/grub/grub.cfg ]] && chmod 600 /boot/grub/grub.cfg 2>/dev/null   # a kernel update rewrites it as 444
if command -v visudo >/dev/null; then visudo -c >/dev/null 2>&1 || { warn "sudoers is INVALID — fix before logout!"; ((PROBLEMS++)); }; fi
pam_sanity_ok || { warn "PAM looks broken — keep your root shell open and verify you can log in!"; ((PROBLEMS++)); }
if $NEED_SSH; then mkdir -p /run/sshd; sshd -t >/dev/null 2>&1 || { warn "sshd_config invalid"; ((PROBLEMS++)); }; fi
extra_uid0=$(awk -F: '$3==0{print $1}' /etc/passwd | grep -vx root | tr '\n' ' ')
[[ -n $extra_uid0 ]] && { warn "Still UID-0 accounts besides root: $extra_uid0"; ((PROBLEMS++)); }
dup=$(awk -F: '{c[$3]++} END{for(u in c) if(c[u]>1) print u}' /etc/passwd)
[[ -n $dup ]] && warn "Duplicate UID(s): $dup"
for g in "${CRIT_GROUPS[@]}"; do
  ok=0; for u in ${g#*|}; do systemctl is-active --quiet "$u" 2>/dev/null && ok=1; done
  ((ok)) || { warn "README-critical service '${g%%|*}' is NOT running (${g#*|}) — penalty risk! Check: systemctl status"; ((PROBLEMS++)); }
done

{ echo; echo "=== QUICK MANUAL CHECKLIST (things a script shouldn't automate) ==="
  echo " [ ] Re-read the README; do every FORENSICS question and scored task it lists."
  echo " [ ] Confirm the admin/standard-user split matches the README exactly."
  echo " [ ] Firefox ESR / Chromium, LibreOffice and the kernel are fully updated."
  echo " [ ] Review enabled-services.txt and listening-ports.txt; disable anything unexplained."
  echo " [ ] Look over the SUID/SGID, world-writable and orphaned-file lists above."
  echo " [ ] Check /etc/hosts for bogus redirects; check browser homepage/proxy settings."
  echo " [ ] For each required service, verify its config against CIS / the README."
  echo " [ ] Empty the trash of deleted users only after you've answered forensics questions."
  echo; } >>"$REPORT"

# /etc/hosts: anything beyond localhost/this hostname/IPv6 defaults is shown and you decide
HN=$(hostname 2>/dev/null); HNF=$(hostname -f 2>/dev/null)
HOSTS_OK="^(localhost|localhost\.localdomain|ip6-localhost|ip6-loopback|ip6-allnodes|ip6-allrouters|ip6-localnet|ip6-mcastprefix|ip6-allhosts${HN:+|${HN//./\\.}|${HN//./\\.}\..*}${HNF:+|${HNF//./\\.}})$"
mapfile -t HL </etc/hosts; HCH=0
for ln in "${HL[@]}"; do
  t=${ln%%#*}; read -r ip names <<<"$t"; [[ -z $ip ]] && continue
  hbad=0; [[ $ip =~ ^(127\.|::1$|fe00::|ff0[0-9]::) ]] || hbad=1
  for nm in $names; do [[ ${nm,,} =~ $HOSTS_OK ]] || hbad=1; done
  ((hbad)) || continue
  echo "${Y}   /etc/hosts:${N} $ln"
  review "[!] Unusual /etc/hosts entry: $ln"
  if ask_yn "   Comment out this /etc/hosts entry? (yes unless the README needs it)"; then
    backup_file /etc/hosts; comment_line /etc/hosts "$ln" "disabled by CP script"; ((HCH++)); fi
done
((HCH)) && log "Disabled $HCH unusual /etc/hosts entr(ies) (redirects/blocks)"
chmod 644 /etc/hosts; chown root:root /etc/hosts
{ echo "--- /etc/resolv.conf nameservers (verify these are expected, not attacker DNS) ---"
  grep -E '^[[:space:]]*nameserver' /etc/resolv.conf 2>/dev/null | sed 's/^/   /'; echo; } >>"$REPORT"

#---------------------------------- DONE --------------------------------------
chown -R "$MAIN_USER": "$OUT" 2>/dev/null
find "$OUT" -type d -exec chmod 700 {} + 2>/dev/null
find "$OUT" -type f -exec chmod 600 {} + 2>/dev/null

section "Done"
log "Hardening finished in $(ts)."
echo
echo "${G}${W}================= SCRIPT COMPLETE =================${N}"
echo " Removed packages : ${#REMOVED_PKGS[@]}"
echo " Report (READ IT) : ${W}$REPORT${N}"
echo " Full log         : $LOG"
echo " Backups of /etc  : $BACKUP/etc.tar.gz"
echo " Quarantine       : $QUAR"
if ((PROBLEMS)); then
  echo "${R}${W} $PROBLEMS CRITICAL ISSUE(S) — fix them before you log out (see above).${N}"
else
  echo "${G} No critical issues detected by the self-check.${N}"
fi
echo
echo "${Y}DO THIS NOW, before logging out, using the root terminal you kept open:${N}"
echo "   1. Open REVIEW-ME.txt and work through it — a lot of points live there."
echo "   2. In a NEW terminal:  su - $MAIN_USER   then:  sudo echo ok   (confirm login + sudo still work)."
echo "      (If you were just added to the sudo group, log out and back in first.)"
echo "      3 wrong passwords now LOCK an account for 10 minutes. To unlock early (from a root shell):"
echo "      faillock --user NAME --reset"
echo "   3. Only then close your spare root shell."
echo
echo "${C}Reminder: the biggest point gains are the README's scored tasks and forensics${N}"
echo "${C}questions — this script handles the generic hardening, not the scenario-specific items.${N}"
if is_installed gdm3; then
  echo
  echo "${Y}Login-screen settings take effect after 'dpkg-reconfigure gdm3' + a reboot.${N}"
  echo "   If you get stuck at the login screen afterwards, Ctrl+Alt+F3 gives a text console to fix it."
  echo "   When you are completely done:  sudo dpkg-reconfigure gdm3  &&  sudo reboot"
fi
