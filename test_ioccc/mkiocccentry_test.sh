#!/usr/bin/env bash
#
# mkiocccentry_test.sh - a test suite for the mkiocccentry tool (not repo)
#
# Copyright (c) 2022-2025 by Landon Curt Noll and Cody Boone Ferguson.
# All Rights Reserved.
#
# Permission to use, copy, modify, and distribute this software and
# its documentation for any purpose and without fee is hereby granted,
# provided that the above copyright, this permission notice and text
# this comment, and the disclaimer below appear in all of the following:
#
#       supporting documentation
#       source copies
#       source works derived from this source
#       binaries derived from this source or from derived source
#
# THE AUTHORS DISCLAIM ALL WARRANTIES WITH REGARD TO THIS SOFTWARE, INCLUDING
# ALL IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE
# AUTHORS BE LIABLE FOR ANY SPECIAL, INDIRECT OR CONSEQUENTIAL DAMAGES OR ANY
# DAMAGES WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN
# ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF OR IN
# CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.
#
# This script and the JSON parser were co-developed in 2022-2025 by Cody Boone
# Ferguson and Landon Curt Noll:
#
#  @xexyl
#	https://xexyl.net		Cody Boone Ferguson
#	https://ioccc.xexyl.net
# and:
#	chongo (Landon Curt Noll, http://www.isthe.com/chongo/index.html) /\oo/\
#
# "Because sometimes even the IOCCC Judges need some help." :-)
#
# We wish to ESPECIALLY thank:
#
#	@ilyakurdyukov		Ilya Kurdyukov
#
# who wrote the original script in 2022. THANK YOU Ilya!
#
# Share and enjoy! :-)

# setup
#


# IOCCC requires use of C locale
#
export LANG="C"
export LC_CTYPE="C"
export LC_NUMERIC="C"
export LC_TIME="C"
export LC_COLLATE="C"
export LC_MONETARY="C"
export LC_MESSAGES="C"
export LC_PAPER="C"
export LC_NAME="C"
export LC_ADDRESS="C"
export LC_TELEPHONE="C"
export LC_MEASUREMENT="C"
export LC_IDENTIFICATION="C"
export LC_ALL="C"


# get tar path
TAR="$(type -P tar 2>/dev/null)"
# Make sure TAR is set:
#
# It's possible that the path could not be obtained so we set it to the default
# in this case.
#
# We could do it via parameter substitution but since it tries to execute the
# command if for some reason the tool ever works without any args specified it
# could make the script block (if we did it via parameter substitution we would
# still have to redirect stderr to /dev/null). It would look like:
#
#   ${TAR:=/usr/bin/tar} 2>/dev/null
#
# but due to the reasons cited above we must rely on the more complicated form:
[[ -z "$TAR" ]] && TAR="/usr/bin/tar"
PATH_TAR_DIRECTORY="$(CDPATH='' cd -- "$(dirname "$TAR")" && pwd -P)"
status=$?
if [[ ${status} -ne 0 ]]; then
    echo "$0: ERROR: could not resolve the directory containing PATH tar: $TAR" 1>&2
    exit 9
fi
PATH_TAR="$PATH_TAR_DIRECTORY/$(basename "$TAR")"

# get ls path
LS="$(type -P ls 2>/dev/null)"
# Make sure LS is set:
#
# It's possible that the path could not be obtained so we set it to the default
# in this case.
#
# We could do it via parameter substitution but since it tries to execute the
# command if for some reason the tool ever works without any args specified it
# could make the script block (if we did it via parameter substitution we would
# still have to redirect stderr to /dev/null). It would look like:
#
#   ${LS:=/bin/ls} 2>/dev/null
#
# but due to the reasons cited above we must rely on the more complicated form:
[[ -z "$LS" ]] && LS="/bin/ls"

# get make path
MAKE="$(type -P make 2>/dev/null)"
# Make sure MAKE is set:
#
# It's possible that the path could not be obtained so we set it to the default
# in this case.
#
# We could do it via parameter substitution but since it tries to execute the
# command if for some reason the tool ever works without any args specified it
# could make the script block (if we did it via parameter substitution we would
# still have to redirect stderr to /dev/null). It would look like:
#
#   ${MAKE:=/bin/ls} 2>/dev/null
#
# but due to the reasons cited above we must rely on the more complicated form:
[[ -z "$MAKE" ]] && MAKE="/usr/bin/make"



export TXZCHK="./txzchk"
export FNAMCHK="./test_ioccc/fnamchk"

export MKIOCCCENTRY_TEST_VERSION="2.1.3 2026-03-14"
export USAGE="usage: $0 [-h] [-V] [-v level] [-J level] [-t tar] [-T txzchk] [-l ls] [-F fnamchk] [-m make] [-Z topdir]

    -h              print help and exit
    -V              print version and exit
    -v level        flag ignored
    -J level	    set JSON verbosity level
    -t tar	    path to tar that accepts -J option (def: $TAR)
    -T txzchk	    path to tar (def: $TXZCHK)
    -l ls	    path to ls executable (def: $LS)
    -F fnamchk	    path to fnamchk executable (def: $FNAMCHK)
    -m make         path to make (def: $MAKE)
    -Z topdir	    top level build directory (def: try . or ..)

Exit codes:
     0   all tests are OK
     2   -h and help string printed or -V and version string printed
     3	 command line error
 >= 10   some make action exited non-zero

mkiocccentry_test.sh version: $MKIOCCCENTRY_TEST_VERSION"

export V_FLAG="0"
export J_FLAG="0"
export EXIT_CODE="0"
export TOPDIR=

# parse args
#
while getopts :hv:J:Vt:T:el:F:m:Z: flag; do
    case "$flag" in
    h)	echo "$USAGE" 1>&2
	exit 2
	;;
    V)	echo "$MKIOCCCENTRY_TEST_VERSION"
	exit 2
	;;
    v)	V_FLAG="$OPTARG";
	;;
    J)	J_FLAG="$OPTARG";
	;;
    Z)	TOPDIR="$OPTARG";
	;;
    t)  TAR="$OPTARG";
	;;
    T)	TXZCHK="$OPTARG";
	;;
    l)	LS="$OPTARG";
	;;
    F)	FNAMCHK="$OPTARG";
	;;
    m)  MAKE="$OPTARG";
        ;;
    \?) echo "$0: ERROR: invalid option: -$OPTARG" 1>&2
	echo 1>&2
	echo "$USAGE" 1>&2
	exit 3
	;;
    :)	echo "$0: ERROR: option -$OPTARG requires an argument" 1>&2
	echo 1>&2
	echo "$USAGE" 1>&2
	exit 3
	;;
    *)
	;;
    esac
done

# check args
#
shift $(( OPTIND - 1 ));
if [[ $# -ne 0 ]]; then
    echo "$0: ERROR: expected 0 arguments, found $#" 1>&2
    exit 3
fi

# change to the top level directory as needed
#
if [[ -n $TOPDIR ]]; then
    if [[ ! -d $TOPDIR ]]; then
	echo "$0: ERROR: -Z $TOPDIR given: not a directory: $TOPDIR" 1>&2
	exit 3
    fi
    if [[ $V_FLAG -ge 1 ]]; then
	echo "$0: debug[1]: -Z $TOPDIR given, about to cd $TOPDIR" 1>&2
    fi
    # SC2164 (warning): Use 'cd ... || exit' or 'cd ... || return' in case cd fails.
    # https://www.shellcheck.net/wiki/SC2164
    # shellcheck disable=SC2164
    cd "$TOPDIR"
    status="$?"
    if [[ $status -ne 0 ]]; then
	echo "$0: ERROR: -Z $TOPDIR given: cd $TOPDIR exit code: $status" 1>&2
	exit 3
    fi
elif [[ -f mkiocccentry.c ]]; then
    TOPDIR="$PWD"
    if [[ $V_FLAG -ge 3 ]]; then
	echo "$0: debug[3]: assume TOPDIR is .: $TOPDIR" 1>&2
    fi
elif [[ -f ../mkiocccentry.c ]]; then
    cd ..
    status="$?"
    if [[ $status -ne 0 ]]; then
	echo "$0: ERROR: cd .. exit code: $status" 1>&2
	exit 3
    fi
    TOPDIR="$PWD"
    if [[ $V_FLAG -ge 3 ]]; then
	echo "$0: debug[3]: assume TOPDIR is ..: $TOPDIR" 1>&2
    fi
else
    echo "$0: ERROR: cannot determine TOPDIR, use -Z topdir" 1>&2
    exit 3
fi
if [[ $V_FLAG -ge 3 ]]; then
    echo "$0: debug[3]: TOPDIR is the current directory: $TOPDIR" 1>&2
fi

# working locations - adjust as needed
#
export Makefile="test_ioccc/Makefile.test"
export WORKDIR="test_ioccc/workdir"
export WORKDIR_GOOD="$WORKDIR/good"
export WORKDIR_BAD="$WORKDIR/bad"
export topdir="test_ioccc/topdir"
export topdir_topdir="test_ioccc/topdir/topdir"
export topdir_topdir_topdir_topdir_topdir_head="a"
export topdir_topdir_topdir_topdir_topdir_tail="$topdir_topdir_topdir_topdir_topdir_head/b/c/d/e"
export topdir_topdir_topdir_topdir_topdir="test_ioccc/topdir/$topdir_topdir_topdir_topdir_topdir_tail"

# clean out test directories first
rm -rf -- "${WORKDIR}" "${topdir}" "${topdir_topdir}" "${topdir_topdir_topdir_topdir_topdir}"
# be sure the working locations exist
#
mkdir -p -- "${WORKDIR}" "${WORKDIR_GOOD}" "${WORKDIR_BAD}" "${topdir}"
status=$?
if [[ ${status} -ne 0 ]]; then
    echo "$0: ERROR: error in creating working dirs: mkdir -p -- ${WORKDIR} ${WORKDIR_GOOD} ${WORKDIR_BAD} ${topdir}" 1>&2
    exit 9
fi

# firewall
#
# we need a working directory
if [[ ! -d ${WORKDIR_GOOD} ]]; then
    echo "$0: ERROR: good WORKDIR not found: ${WORKDIR_GOOD}" 1>&2
    exit 9
fi
if [[ ! -d ${WORKDIR_BAD} ]]; then
    echo "$0: ERROR: bad WORKDIR not found: ${WORKDIR_BAD}" 1>&2
    exit 9
fi
# we also need the source directory
if [[ ! -d ${topdir} ]]; then
    echo "$0: ERROR: topdir not found: ${topdir}" 1>&2
    exit 9
fi

# if we are testing mkiocccentry we best have mkiocccentry! :-)
if [[ ! -x ./mkiocccentry ]]; then
    echo "$0: ERROR: executable not found: ./mkiocccentry" 1>&2
    exit 9
fi

# we need fnamchk
if [[ ! -x "${FNAMCHK}" ]]; then
    echo "$0: ERROR: fnamchk executable not found: ${FNAMCHK}" 1>&2
    exit 9
fi

# we need access to ls as well
if [[ ! -x "${LS}" ]]; then
    echo "$0: ERROR: executable ls not found: $LS" 1>&2
    exit 9
fi
# we need txzchk as well
if [[ ! -x "${TXZCHK}" ]]; then
    echo "$0: ERROR: executable not found: $TXZCHK" 1>&2
    exit 9
fi
# And we certainly need some tar to throw some feathers on!
#
# Well actually we DON'T want to throw feathers on it but we can't test txzchk
# without some tar now can we? :-)
if [[ ! -x "${TAR}" ]]; then
    echo "$0: ERROR: executable not found: $TAR" 1>&2
    exit 9
fi

# we need this for later and to make sure it's removed now
#
LONG_FILENAME="ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff"
# clean out the WORKDIR area
workdir_esc="${WORKDIR}"
test "${WORKDIR:0:1}" = "-" && workdir_esc=./"${WORKDIR}"
find "${workdir_esc}" -mindepth 1 -depth -delete
mkdir -p -- "${WORKDIR}" "${WORKDIR_GOOD}" "${WORKDIR_BAD}"
export TEST_NAME TESTDIR

# prep for a good submission test
#
# Answers as of mkiocccentry version: 2.1.1 2025-08-28
#
TEST_NAME="test-0"
TESTDIR="$WORKDIR_GOOD/$TEST_NAME"
answers()
{
cat <<"EOF"
test
0
title-for-entry0
abstract for entry #0
5
author0 middle0 thisisaveryverylonglastname0
AU
user0@example.com
https://a.host0.example.com/index.html
https://b.host0.example.com/index.html
@mastodon0@example.com
@github0
an affiliation for #0 author
y

author1 middle1a middle1b last1
UK






y
replaced_author1_handle
EOF
# Avoid triggering an out of date shellcheck bug by using encoded hex characters
printf "Author2 \\xc3\\xa5\\xe2\\x88\\xab\\xc3\\xa7\\xe2\\x88\\x82\\xc2\\xb4\\xc6\\x92\\xc2\\xa9 LAST2\\n"
cat <<"EOF"
US
user2@example.com
http://c.host2.example.com/index.html
http://d.host2.example.com/index.html
@mastodon2@example.com
@github2
an affiliation for #2 author
n

author3 middle3 last3
AU
user0@example.com
https://e.host0.example.com/index.html
https://f.host0.example.com/index.html
@mastodon3@example.com
@github3
an affiliation for #3 author
n
author3_last3
@#$%^
AU
user0@example.com
https://g.host0.example.com/index.html

@mastodon4@example.com
@github4
an affiliation for #4 author
y

ANSWERS_EOF
EOF
}
rm -f answers.txt
# Retrieve the answers version from mkiocccentry.c and write to answers file:
grep -E '^#define MKIOCCCENTRY_ANSWERS_VERSION' soup/version.h | cut -d' ' -f3 | sed 's/"//g' >answers.txt
# Append answers + EOF marker
#
# We disable this shellcheck error because answers already is defined but we
# redefine it as well. The error is ironically erroneous as if one is to move up
# in the file they'll see that answers is actually defined above as well.
#
# SC2218 (error): This function is only defined later. Move the definition up.
# https://www.shellcheck.net/wiki/SC2218
# shellcheck disable=SC2218
answers >>answers.txt

# test a good submission
#
# fake a submission that only has the required files
#
test -f "${topdir}"/Makefile || cat "${Makefile}" >"${topdir}"/Makefile
test -f "${topdir}"/remarks.md || cat README.md >"${topdir}"/remarks.md
test -f "${topdir}"/prog.c || echo "int main(){}" >"${topdir}"/prog.c
# delete the work directory for next test
find "${workdir_esc}" -mindepth 1 -depth -delete
mkdir -p -- "${WORKDIR}" "${WORKDIR_GOOD}" "${WORKDIR_BAD}"
# Use a relative tar symlink for this run to verify it still works after chdir.
TAR_DIRECTORY="$(CDPATH='' cd -- "$(dirname "$TAR")" && pwd -P)"
status=$?
if [[ ${status} -ne 0 ]]; then
    echo "$0: ERROR: could not resolve the directory containing tar: $TAR" 1>&2
    exit 9
fi
TAR_WRAPPER_DIRECTORY="$(CDPATH='' cd -- "$WORKDIR" && pwd -P)"
status=$?
if [[ ${status} -ne 0 ]]; then
    echo "$0: ERROR: could not resolve the tar wrapper directory: $WORKDIR" 1>&2
    exit 9
fi
TAR_WRAPPER="$WORKDIR/tar-wrapper"
TAR_WRAPPER_TARGET="$WORKDIR/tar-wrapper-target"
TAR_WRAPPER_MARKER="$TAR_WRAPPER_DIRECTORY/tar-wrapper-invoked"
TAR_ABSOLUTE="$TAR_DIRECTORY/$(basename "$TAR")"
# shellcheck disable=SC2016
if ! printf '#!/usr/bin/env bash\nprintf "%%s\\n" "$0" "$@" >> %q\nexec %q "$@"\n' \
    "$TAR_WRAPPER_MARKER" "$TAR_ABSOLUTE" > "$TAR_WRAPPER_TARGET" ||
   ! chmod +x "$TAR_WRAPPER_TARGET" ||
   ! ln -s "$(basename "$TAR_WRAPPER_TARGET")" "$TAR_WRAPPER"; then
    echo "$0: ERROR: could not create relative recording tar wrapper: $TAR_WRAPPER" 1>&2
    rm -f -- "$TAR_WRAPPER" "$TAR_WRAPPER_TARGET" "$TAR_WRAPPER_MARKER"
    exit 9
fi
# test empty prog.c, ignoring the warning about it
echo "# $TEST_NAME - this good submission must PASS"
echo
echo "./mkiocccentry -y -Y -q -W -i answers.txt -m $MAKE -F $FNAMCHK -t $TAR_WRAPPER -T $TXZCHK -e -l $LS  -v $V_FLAG -J $J_FLAG -- ${WORKDIR_GOOD} ${topdir}"
./mkiocccentry -y -Y -q -W -i answers.txt -m "$MAKE" -F "$FNAMCHK" -t "$TAR_WRAPPER" -T "$TXZCHK" -e -l "$LS"  -v "$V_FLAG" -J "$J_FLAG" -- "${WORKDIR_GOOD}" "${topdir}"
status=$?
rm -f -- "$TAR_WRAPPER"
if [[ ${status} -ne 0 ]]; then
    rm -f -- "$TAR_WRAPPER_TARGET" "$TAR_WRAPPER_MARKER"
    echo "$0: ERROR: mkiocccentry non-zero exit code: $status" 1>&2
    exit "${status}"
fi
if [[ ! -s "$TAR_WRAPPER_MARKER" ]]; then
    rm -f -- "$TAR_WRAPPER_TARGET"
    echo "$0: ERROR: mkiocccentry did not invoke the selected tar wrapper" 1>&2
    exit 15
fi
TAR_WRAPPER_INVOKED_AS="$(head -n 1 "$TAR_WRAPPER_MARKER")"
if [[ "${TAR_WRAPPER_INVOKED_AS##*/}" != "$(basename "$TAR_WRAPPER")" ]] ||
   ! grep -Fqx -- "--format=v7" "$TAR_WRAPPER_MARKER" ||
   ! grep -Fqx -- "-cJf" "$TAR_WRAPPER_MARKER"; then
    rm -f -- "$TAR_WRAPPER_TARGET" "$TAR_WRAPPER_MARKER"
    echo "$0: ERROR: mkiocccentry did not use the relative tar wrapper for archive creation" 1>&2
    exit 15
fi
rm -f -- "$TAR_WRAPPER_TARGET" "$TAR_WRAPPER_MARKER"

# Verify that the default tar is resolved through PATH, not from the invocation
# directory, and that txzchk receives that same resolved tar path.
TAR_PROBE_DIRECTORY="$WORKDIR/tar-path-probe"
TAR_PROBE_WRAPPER="$TAR_PROBE_DIRECTORY/tar"
TAR_PROBE_MARKER="$PWD/$TAR_PROBE_DIRECTORY/tar-wrapper-invoked"
WORKDIR_DEFAULT="$WORKDIR/default-tar"
if ! mkdir -p -- "$TAR_PROBE_DIRECTORY" "$WORKDIR_DEFAULT" ||
   ! ln -s -- "$PWD/chkentry" "$TAR_PROBE_DIRECTORY/chkentry"; then
    echo "$0: ERROR: could not prepare the tar probe directories and chkentry link" 1>&2
    exit 9
fi
# shellcheck disable=SC2016
if ! printf '#!/bin/sh\nprintf "%%s\\n" "$0" "$@" > %q || exit 1\nexec %q "$@"\n' \
    "$TAR_PROBE_MARKER" "$PATH_TAR" > "$TAR_PROBE_WRAPPER" ||
   ! chmod +x "$TAR_PROBE_WRAPPER"; then
    rm -f -- "$TAR_PROBE_WRAPPER" "$TAR_PROBE_MARKER"
    echo "$0: ERROR: could not create the local tar path-probe wrapper: $TAR_PROBE_WRAPPER" 1>&2
    exit 9
fi
TOPDIR="$PWD"
absolute_tool_path()
{
    case "$1" in
    /*) printf '%s\n' "$1" ;;
    *) printf '%s/%s\n' "$TOPDIR" "$1" ;;
    esac
}
FNAMCHK_ABSOLUTE="$(absolute_tool_path "$FNAMCHK")"
TXZCHK_ABSOLUTE="$(absolute_tool_path "$TXZCHK")"
MAKE_ABSOLUTE="$(absolute_tool_path "$MAKE")"
LS_ABSOLUTE="$(absolute_tool_path "$LS")"
CHKSUBMIT_ABSOLUTE="$(absolute_tool_path "$TOPDIR/chksubmit")"

run_default_tar_probe_without_path()
{
    local path_mode=$1

    (
        CDPATH='' cd -- "$TAR_PROBE_DIRECTORY" || exit 9
        local -a mkiocccentry_command=(
            "$TOPDIR/mkiocccentry" -v 3 -a "$TOPDIR/answers.txt" -i "$TOPDIR/answers.txt"
            "$TOPDIR/$WORKDIR_DEFAULT" "$TOPDIR/$topdir"
        )
        if [[ "$path_mode" == "unset" ]]; then
            exec /usr/bin/env -u PATH "${mkiocccentry_command[@]}"
        else
            exec /usr/bin/env PATH= "${mkiocccentry_command[@]}"
        fi
    )
}
for path_mode in unset empty; do
    rm -f -- "$TAR_PROBE_MARKER"
    echo "# $TEST_NAME - default tar must not come from the invocation directory with PATH $path_mode"
    echo
    if output="$(run_default_tar_probe_without_path "$path_mode" 2>&1)"; then
        status=0
    else
        status=$?
    fi
    if [[ ${status} -eq 0 ]] ||
       ! grep -Fq -- "-a answers and -i answers cannot be used together" <<<"$output"; then
        rm -f -- "$TAR_PROBE_MARKER"
        echo "$0: ERROR: mkiocccentry did not reach its post-discovery argument check with PATH $path_mode" 1>&2
        printf '%s\n' "$output" 1>&2
        exit 15
    fi
    if ! grep -Fq -- "found tar at: /usr/bin/tar" <<<"$output" &&
       ! grep -Fq -- "found tar at: /bin/tar" <<<"$output"; then
        rm -f -- "$TAR_PROBE_MARKER"
        echo "$0: ERROR: mkiocccentry did not resolve tar from an absolute fallback with PATH $path_mode" 1>&2
        printf '%s\n' "$output" 1>&2
        exit 15
    fi
    if [[ -e "$TAR_PROBE_MARKER" ]]; then
        rm -f -- "$TAR_PROBE_MARKER"
        echo "$0: ERROR: default tar resolution executed a tar from the invocation directory with PATH $path_mode" 1>&2
        exit 15
    fi
done

TAR_PROBE_PATH_BIN="$PWD/$WORKDIR/tar-path-bin"
TAR_PROBE_PATH_WRAPPER="$TAR_PROBE_PATH_BIN/tar"
TAR_PROBE_PATH_MARKER="$TAR_PROBE_PATH_BIN/tar-wrapper-invoked"
# shellcheck disable=SC2016
if ! mkdir -p -- "$TAR_PROBE_PATH_BIN" ||
   ! printf '#!/usr/bin/env bash\nprintf "%%s\\n" "$@" >> %q || exit 1\nexec %q "$@"\n' \
       "$TAR_PROBE_PATH_MARKER" "$TAR_ABSOLUTE" > "$TAR_PROBE_PATH_WRAPPER" ||
   ! chmod +x "$TAR_PROBE_PATH_WRAPPER"; then
    rm -f -- "$TAR_PROBE_PATH_WRAPPER" "$TAR_PROBE_WRAPPER"
    echo "$0: ERROR: could not create the PATH tar wrapper: $TAR_PROBE_PATH_WRAPPER" 1>&2
    exit 9
fi

# Resolve relative PATH entries before entering the probe directory.
PATH_WITHOUT_PROBE="$TAR_PROBE_PATH_BIN"
path_entries="${PATH-}:"
while [[ -n "$path_entries" ]]; do
    path_entry="${path_entries%%:*}"
    path_entries="${path_entries#*:}"
    path_entry="$(absolute_tool_path "${path_entry:-.}")"
    if [[ ! "$path_entry" -ef "$TAR_PROBE_DIRECTORY" ]]; then
        PATH_WITHOUT_PROBE+=":$path_entry"
    fi
done

echo "# $TEST_NAME - default tar must come from PATH, not the invocation directory"
echo
(
    CDPATH='' cd -- "$TAR_PROBE_DIRECTORY" &&
    PATH="$PATH_WITHOUT_PROBE" "$TOPDIR/mkiocccentry" \
        -y -Y -q -W -i "$TOPDIR/answers.txt" -m "$MAKE_ABSOLUTE" \
        -F "$FNAMCHK_ABSOLUTE" -T "$TXZCHK_ABSOLUTE" -e -l "$LS_ABSOLUTE" \
        -C "$CHKSUBMIT_ABSOLUTE" -x -- "$TOPDIR/$WORKDIR_DEFAULT" "$TOPDIR/$topdir"
)
status=$?
TAR_PROBE_PATH_USED=0
if [[ -s "$TAR_PROBE_PATH_MARKER" ]] &&
   grep -Fqx -- "-cJf" "$TAR_PROBE_PATH_MARKER" &&
   grep -Fqx -- "-tJvf" "$TAR_PROBE_PATH_MARKER"; then
    TAR_PROBE_PATH_USED=1
fi
if [[ ${status} -ne 0 ]]; then
    rm -f -- "$TAR_PROBE_MARKER"
    rm -f -- "$TAR_PROBE_WRAPPER" "$TAR_PROBE_DIRECTORY/chkentry" "$TAR_PROBE_PATH_WRAPPER" "$TAR_PROBE_PATH_MARKER"
    echo "$0: ERROR: mkiocccentry failed while testing default tar discovery: $status" 1>&2
    exit "$status"
fi
if [[ -e "$TAR_PROBE_MARKER" ]]; then
    rm -f -- "$TAR_PROBE_MARKER"
    rm -f -- "$TAR_PROBE_WRAPPER" "$TAR_PROBE_DIRECTORY/chkentry" "$TAR_PROBE_PATH_WRAPPER" "$TAR_PROBE_PATH_MARKER"
    echo "$0: ERROR: default tar resolution executed a tar from the invocation directory" 1>&2
    exit 15
elif [[ $TAR_PROBE_PATH_USED -eq 0 ]]; then
    rm -f -- "$TAR_PROBE_WRAPPER" "$TAR_PROBE_DIRECTORY/chkentry" "$TAR_PROBE_PATH_WRAPPER" "$TAR_PROBE_PATH_MARKER"
    echo "$0: ERROR: the PATH tar did not create and list the archive" 1>&2
    exit 15
fi

# The standalone txzchk check must use the PATH tar too, and PATH includes xz
# so listing this valid archive does not depend on an empty-PATH compressor.
TAR_PROBE_ARCHIVES=("$TOPDIR/$WORKDIR_DEFAULT"/*.txz)
if [[ ! -f "${TAR_PROBE_ARCHIVES[0]}" ]]; then
    echo "$0: ERROR: no archive found for standalone txzchk tar discovery test" 1>&2
    rm -f -- "$TAR_PROBE_WRAPPER" "$TAR_PROBE_DIRECTORY/chkentry" "$TAR_PROBE_PATH_WRAPPER" "$TAR_PROBE_PATH_MARKER"
    exit 9
fi
TAR_PROBE_ARCHIVE="${TAR_PROBE_ARCHIVES[0]}"
rm -f -- "$TAR_PROBE_PATH_MARKER" "$TAR_PROBE_MARKER"
echo "# $TEST_NAME - standalone txzchk must resolve tar through PATH"
echo
(
    CDPATH='' cd -- "$TAR_PROBE_DIRECTORY" &&
    PATH="$PATH_WITHOUT_PROBE" "$TXZCHK_ABSOLUTE" -x -F "$FNAMCHK_ABSOLUTE" -- "$TAR_PROBE_ARCHIVE"
)
status=$?
TAR_PROBE_PATH_USED=0
if [[ -s "$TAR_PROBE_PATH_MARKER" ]] &&
   grep -Fqx -- "-tJvf" "$TAR_PROBE_PATH_MARKER"; then
    TAR_PROBE_PATH_USED=1
fi
rm -f -- "$TAR_PROBE_WRAPPER" "$TAR_PROBE_DIRECTORY/chkentry" "$TAR_PROBE_PATH_WRAPPER" "$TAR_PROBE_PATH_MARKER"
if [[ ${status} -ne 0 ]]; then
    rm -f -- "$TAR_PROBE_MARKER"
    echo "$0: ERROR: standalone txzchk failed while testing default tar discovery: $status" 1>&2
    exit "$status"
fi
if [[ -e "$TAR_PROBE_MARKER" ]] || [[ $TAR_PROBE_PATH_USED -eq 0 ]]; then
    rm -f -- "$TAR_PROBE_MARKER"
    echo "$0: ERROR: standalone txzchk did not use the PATH tar wrapper" 1>&2
    exit 15
fi

# end of test check
#
if [[ ! -d $TESTDIR ]]; then
    echo "$0: ERROR: missing result directory: $TESTDIR" 1>&2
    exit 10
fi
echo "--"

# prep for a good submission test
#
# Answers as of mkiocccentry version: 2.1.1 2025-08-28
#
TEST_NAME="test-1"
TESTDIR="$WORKDIR_GOOD/$TEST_NAME"
answers()
{
cat <<"EOF"
test
1
title-for-entry0
abstract for entry #0
5
author0 middle0 thisisaveryverylonglastname0
AU
user0@example.com
https://a.host0.example.com/index.html
https://b.host0.example.com/index.html
@mastodon0@example.com
@github0
an affiliation for #0 author
y

author1 middle1a middle1b last1
UK






n
replaced_author1_handle
EOF
# Avoid triggering an out of date shellcheck bug by using encoded hex characters
printf "Author2 \\xc3\\xa5\\xe2\\x88\\xab\\xc3\\xa7\\xe2\\x88\\x82\\xc2\\xb4\\xc6\\x92\\xc2\\xa9 LAST2\\n"
cat <<"EOF"
US
user2@example.com
http://c.host2.example.com/index.html
http://d.host2.example.com/index.html
@mastodon2@example.com
@github2
an affiliation for #2 author
y

author3 middle3 last3
AU
user0@example.com
https://e.host0.example.com/index.html
https://f.host0.example.com/index.html
@mastodon3@example.com
@github3
an affiliation for #3 author
y
author3_last3
@#$%^
AU
user0@example.com
https://g.host0.example.com/index.html

@mastodon4@example.com
@github4
an affiliation for #4 author
y

ANSWERS_EOF
EOF
}
rm -f answers.txt
# Retrieve the answers version from mkiocccentry.c and write to answers file:
grep -E '^#define MKIOCCCENTRY_ANSWERS_VERSION' soup/version.h | cut -d' ' -f3 | sed 's/"//g' >answers.txt
# Append answers + EOF marker
#
# We disable this shellcheck error because answers already is defined but we
# redefine it as well. The error is ironically erroneous as if one is to move up
# in the file they'll see that answers is actually defined above as well.
#
# SC2218 (error): This function is only defined later. Move the definition up.
# https://www.shellcheck.net/wiki/SC2218
# shellcheck disable=SC2218
answers >>answers.txt

# fake some required, extra and optional files
#
mkdir -p "${topdir_topdir}"
test -f "${topdir}"/Makefile || cat "${Makefile}" >"${topdir}"/Makefile
test -f "${topdir}"/remarks.md || cat README.md >"${topdir}"/remarks.md
test -f "${topdir}"/extra1 || echo "123" >"${topdir}"/extra1
test -f "${topdir}"/extra2 || echo "456" >"${topdir}"/extra2
test -f "${topdir}"/try.sh || echo "exit 0" > "${topdir}"/try.sh
test -f "${topdir}"/try.alt.sh || echo "exit 0" > "${topdir}"/try.alt.sh
test -f "${topdir}"/prog.alt.c || touch "${topdir}"/prog.alt.c

# test a good submission
#
rm -f "${topdir}"/prog.c
:> "${topdir}"/prog.c
# test empty prog.c, ignoring the warning about it
echo
echo "# $TEST_NAME - this good submission must PASS"
echo
echo "./mkiocccentry -y -Y -q -W -i answers.txt -m $MAKE -F $FNAMCHK -t $TAR -T $TXZCHK -e -l $LS  -v $V_FLAG -J $J_FLAG -- ${WORKDIR_GOOD} ${topdir}"
./mkiocccentry -y -Y -q -W -i answers.txt -m "$MAKE" -F "$FNAMCHK" -t "$TAR" -T "$TXZCHK" -e -l "$LS"  -v "$V_FLAG" -J "$J_FLAG" -- "${WORKDIR_GOOD}" "${topdir}"
status=$?
if [[ ${status} -ne 0 ]]; then
    echo "$0: ERROR: mkiocccentry non-zero exit code: $status" 1>&2
    exit "${status}"
fi

# end of test check
#
if [[ ! -d $TESTDIR ]]; then
    echo "$0: ERROR: missing result directory: $TESTDIR" 1>&2
    exit 11
fi
echo "--"

# Form 'submissions' that are unlikely to win the IOCCC :-)
#
test -f "${topdir}"/prog.c || {
cat >"${topdir}"/prog.c <<"EOF"
#include <stdio.h>
int main(void) { puts("Hello, World!"); }
EOF
}

# prep for a good submission test
#
# Answers as of mkiocccentry version: 2.1.1 2025-08-28
#
TEST_NAME="test-2"
TESTDIR="$WORKDIR_GOOD/$TEST_NAME"
answers()
{
cat <<"EOF"
test
2
title-for-entry0
abstract for entry #0
5
author0 middle0 thisisaveryverylonglastname0
AU
user0@example.com
https://h.host0.example.com/index.html
https://i.host0.example.com/index.html
@mastodon0@example.com
@github0
an affiliation for #0 author
y

author1 middle1a middle1b last1
UK






n
replaced_author1_handle
EOF
# Avoid triggering an out of date shellcheck bug by using encoded hex characters
printf "Author2 \\xc3\\xa5\\xe2\\x88\\xab\\xc3\\xa7\\xe2\\x88\\x82\\xc2\\xb4\\xc6\\x92\\xc2\\xa9 LAST2\\n"
cat <<"EOF"
US
user2@example.com
http://j.host2.example.com/index.html
http://k.host2.example.com/index.html
@mastodon2@example.com
@github2
an affiliation for #2 author
y

author3 middle3 last3
AU
user0@example.com
https://l.host0.example.com/index.html

@mastodon3@example.com
@github3
an affiliation for #3 author
y
author3_last3
@#$%^
AU
user0@example.com
https://m.host0.example.com/index.html

@mastodon4@example.com
@github4
an affiliation for #4 author
y

ANSWERS_EOF
EOF
}
rm -f answers.txt
# Retrieve the answers version from mkiocccentry.c and write to answers file:
grep -E '^#define MKIOCCCENTRY_ANSWERS_VERSION' soup/version.h | cut -d' ' -f3 | sed 's/"//g' >answers.txt
# Append answers + EOF marker
#
# We disable this shellcheck error because answers already is defined but we
# redefine it as well. The error is ironically erroneous.
#
# SC2218 (error): This function is only defined later. Move the definition up.
# https://www.shellcheck.net/wiki/SC2218
# shellcheck disable=SC2218
answers >>answers.txt

# test a good submission
#
# run the test, looking for an exit
#
echo
echo "# $TEST_NAME - this good submission must PASS"
echo
echo "./mkiocccentry -y -Y -q -i answers.txt -m $MAKE -F $FNAMCHK -t $TAR -T $TXZCHK -e -l $LS -v $V_FLAG -J $J_FLAG -- ${WORKDIR_GOOD} ${topdir}"
./mkiocccentry -y -Y -q -i answers.txt -m "$MAKE" -F "$FNAMCHK" -t "$TAR" -T "$TXZCHK" -e -l "$LS" -v "$V_FLAG" -J "$J_FLAG" -- "${WORKDIR_GOOD}" "${topdir}"
status=$?
if [[ ${status} -ne 0 ]]; then
    echo "$0: ERROR: mkiocccentry non-zero exit code: $status" 1>&2
    exit "${status}"
fi

# end of test check
#
if [[ ! -d $TESTDIR ]]; then
    echo "$0: ERROR: missing result directory: $TESTDIR" 1>&2
    exit 12
fi
echo "--"

# prep for a good submission test
#
# Answers as of mkiocccentry version: 2.1.1 2025-08-28
#
TEST_NAME="12345678-1234-4321-abcd-1234567890ab-3"
TESTDIR="$WORKDIR_GOOD/$TEST_NAME"
answers()
{
cat <<"EOF"
12345678-1234-4321-abcd-1234567890ab
3
title-for-entry0
abstract for entry #0
5
author0 middle0 thisisaveryverylonglastname0
AU
user0@example.com
https://n.host0.example.com/index.html
https://o.host0.example.com/index.html
@mastodon0@example.com
@github0
an affiliation for #0 author
y

author1 middle1a middle1b last1
UK






n
replaced_author1_handle
EOF
# Avoid triggering an out of date shellcheck bug by using encoded hex characters
printf "Author2 \\xc3\\xa5\\xe2\\x88\\xab\\xc3\\xa7\\xe2\\x88\\x82\\xc2\\xb4\\xc6\\x92\\xc2\\xa9 LAST2\\n"
cat <<"EOF"
US
user2@example.com

http://p.host2.example.com/index.html
@mastodon2@example.com
@github2
an affiliation for #2 author
y

author3 middle3 last3
AU
user0@example.com
https://q.host0.example.com/index.html
https://r.host0.example.com/index.html
@mastodon3@example.com
@github3
an affiliation for #3 author
y
author3_last3
@#$%^
AU
user0@example.com
https://s.host0.example.com/index.html
https://t.host0.example.com/index.html
@mastodon4@example.com
@github4
an affiliation for #4 author
y

ANSWERS_EOF
EOF
}
rm -f answers.txt
# Retrieve the answers version from mkiocccentry.c and write to answers file:
grep -E '^#define MKIOCCCENTRY_ANSWERS_VERSION' soup/version.h | cut -d' ' -f3 | sed 's/"//g' >answers.txt
# Append answers + EOF marker
#
# We disable this shellcheck error because answers already is defined but we
# redefine it as well. The error is ironically erroneous.
#
# SC2218 (error): This function is only defined later. Move the definition up.
# https://www.shellcheck.net/wiki/SC2218
# shellcheck disable=SC2218
answers >>answers.txt

# fake a couple more files
#
test -f "${topdir}"/foo || cat SECURITY.md >"${topdir}"/foo
test -f "${topdir}"/bar || cat CODE_OF_CONDUCT.md >"${topdir}"/bar

# test a good submission
#
# run the test, looking for an exit
#
echo
echo "# $TEST_NAME - this good submission must PASS"
echo
echo "./mkiocccentry -y -Y -q -i answers.txt -m $MAKE -F $FNAMCHK -t $TAR -T $TXZCHK -e -l $LS -v $V_FLAG -J $J_FLAG -- ${WORKDIR_GOOD} ${topdir}"
./mkiocccentry -y -Y -q -i answers.txt -m "$MAKE" -F "$FNAMCHK" -t "$TAR" -T "$TXZCHK" -e -l "$LS" -v "$V_FLAG" -J "$J_FLAG" -- "${WORKDIR_GOOD}" "${topdir}"
status=$?
if [[ ${status} -ne 0 ]]; then
    echo "$0: ERROR: mkiocccentry non-zero exit code: $status" 1>&2
    exit "${status}"
fi
echo
echo "--"

# prep for a good submission test
#
# Answers as of mkiocccentry version: 2.1.1 2025-08-28
#
TEST_NAME="test-5"
TESTDIR="$WORKDIR_GOOD/$TEST_NAME"
answers()
{
cat <<"EOF"
test
5
title-for-entry0
abstract for entry #0
5
author0 middle0 thisisaveryverylonglastname0
AU
user0@example.com
https://a.host0.example.com/index.html
https://b.host0.example.com/index.html
@mastodon0@example.com
@github0
an affiliation for #0 author
y

author1 middle1a middle1b last1
UK






y
replaced_author1_handle
EOF
# Avoid triggering an out of date shellcheck bug by using encoded hex characters
printf "Author2 \\xc3\\xa5\\xe2\\x88\\xab\\xc3\\xa7\\xe2\\x88\\x82\\xc2\\xb4\\xc6\\x92\\xc2\\xa9 LAST2\\n"
cat <<"EOF"
US
user2@example.com
http://c.host2.example.com/index.html
http://d.host2.example.com/index.html
@mastodon2@example.com
@github2
an affiliation for #2 author
y

author3 middle3 last3
AU
user0@example.com
https://e.host0.example.com/index.html
https://f.host0.example.com/index.html
@mastodon3@example.com
@github3
an affiliation for #3 author
y
author3_last3
@#$%^
AU
user0@example.com
https://g.host0.example.com/index.html

@mastodon4@example.com
@github4
an affiliation for #4 author
y

ANSWERS_EOF
EOF
}
rm -f answers.txt
# Retrieve the answers version from mkiocccentry.c and write to answers file:
grep -E '^#define MKIOCCCENTRY_ANSWERS_VERSION' soup/version.h | cut -d' ' -f3 | sed 's/"//g' >answers.txt
# Append answers + EOF marker
#
# We disable this shellcheck error because answers already is defined but we
# redefine it as well. The error is ironically erroneous as if one is to move up
# in the file they'll see that answers is actually defined above as well.
#
# SC2218 (error): This function is only defined later. Move the definition up.
# https://www.shellcheck.net/wiki/SC2218
# shellcheck disable=SC2218
answers >>answers.txt

# remove long filename
#
rm -f "${topdir}"/"${LONG_FILENAME}"
# make a file in the subdirectory
#
test -f "${topdir_topdir}/foo" || touch "${topdir_topdir}/foo"

# test a good submission
#
# run the test, looking for an exit
#
echo
echo "# $TEST_NAME - this good submission must PASS"
echo
echo "./mkiocccentry -y -Y -q -i answers.txt -m $MAKE -F $FNAMCHK -t $TAR -T $TXZCHK -e -l $LS -v $V_FLAG -J $J_FLAG -- ${WORKDIR_GOOD} ${topdir}"
./mkiocccentry -y -Y -q -i answers.txt -m "$MAKE" -F "$FNAMCHK" -t "$TAR" -T "$TXZCHK" -e -l "$LS" -v "$V_FLAG" -J "$J_FLAG" -- "${WORKDIR_GOOD}" "${topdir}"
status=$?
if [[ ${status} -ne 0 ]]; then
    echo "$0: ERROR: mkiocccentry non-zero exit code: $status" 1>&2
    exit "${status}"
fi

# end of test check
#
if [[ ! -d $TESTDIR ]]; then
    echo "$0: ERROR: missing result directory: $TESTDIR" 1>&2
    exit 14
fi
echo
echo "--"

# form bad submissions for test_ioccc/chksubmit_test.sh to use
#
echo "# about to form bad submissions for test_ioccc/chksubmit_test.sh to use"
# make another one with no .info.json, based on our last good submission
# directory.
#
cp -a "${WORKDIR_GOOD}/test-5" "${WORKDIR_BAD}/test-1"
rm -f "${WORKDIR_BAD}/test-1/.info.json"

# create another but this one has an invalid .auth.json file in that it has
# invalid JSON
#
cp -a "${WORKDIR_GOOD}/test-5" "${WORKDIR_BAD}/test-2"
chmod u=rw "${WORKDIR_BAD}/test-2/.auth.json"
echo '>' >> "${WORKDIR_BAD}/test-2/.auth.json"
echo

# this next one has no prog.c
cp -a "${WORKDIR_GOOD}/test-5" "${WORKDIR_BAD}/test-3"
chmod u=rw "${WORKDIR_BAD}/test-3/prog.c"
rm -f "${WORKDIR_BAD}/test-3/prog.c"
echo

# this one has an empty remarks.md file and no Makefile
cp -a "${WORKDIR_GOOD}/test-5" "${WORKDIR_BAD}/test-4"
chmod u=rw "${WORKDIR_BAD}/test-4/Makefile" "${WORKDIR_BAD}/test-4/remarks.md"
rm -f "${WORKDIR_BAD}/test-4/Makefile"
:> "${WORKDIR_BAD}/test-4/remarks.md"
echo

# make a more complicated bad submission to test a number of errors
#
mkdir -p -- "${WORKDIR_BAD}/test-5"
mkdir -p -- "${WORKDIR_BAD}/test-5/${topdir_topdir_topdir_topdir_topdir_tail}"
find "${WORKDIR_BAD}/test-5/${topdir_topdir_topdir_topdir_topdir_head}" -type d -print0 | xargs -0 chmod 0755
touch -- "${WORKDIR_BAD}/test-5/${topdir_topdir_topdir_topdir_topdir_tail}/foo"
chmod 0444 "${WORKDIR_BAD}/test-5/${topdir_topdir_topdir_topdir_topdir_tail}/foo"
echo

# this one has an extra file not in the manifest
cp -a "${WORKDIR_GOOD}/test-5" "${WORKDIR_BAD}/test-6"
echo 'Sneaky little hobbitses. Wicked, tricksy, false!' > "${WORKDIR_BAD}/test-6/stray.txt"
echo

echo "# formed a bad submission for test_ioccc/chksubmit_test.sh to use under: $TESTDIR"
echo
echo "--"



# All Done!!! All Done!!! -- Jessica Noll, Age 2
#
echo
echo "# All is OK"
exit 0
