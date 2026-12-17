/*
 * version - official IOCCC toolkit versions
 *
 * "Because even printf has a return value worth paying attention to." :-)
 *
 * Make an IOCCC compressed tarball for an IOCCC submission.
 *
 * We will form the IOCCC entry compressed tarball "by hand" in C.
 * Not in some high level language, but standard vanilla (with a healthy
 * overdose of chocolate :-) ) C.  Why?  Because this is an obfuscated C
 * contest.  But then why isn't this code obfuscated?  Because the IOCCC judges
 * prefer to write in robust unobfuscated code.  Besides, the IOCCC was started
 * as an ironic commentary on the Bourne shell source and finger daemon source.
 * Moreover, irony is well baked-in to the IOCCC.  :-)
 *
 * OK, we do make use of shell scripts to help build and test
 * this repo: but who doesn't use a bit of shell scripting now and then?  :-)
 * Nevertheless, the core of building your IOCCC entry compressed tarball,
 * the code that you, the IOCCC contestant will use, is all written in
 * C because this is the IOCCC.
 *
 * If you do find a problem with this code, please let the us know by opening an
 * issue at the GitHub issues page:
 *
 *      https://github.com/ioccc-src/mkiocccentry/issues
 *
 * Many thanks are due to a number of people who provided important
 * and valuable testing, suggestions, issue reports and GitHub pull
 * requests to this code.  Without their time and effort, this tool
 * would not work very well!
 *
 * Among the GitHub users we wish to thank include these fine developers
 * in alphabetical GitHub username order:
 *
 *      @ilyakurdyukov          Ilya Kurdyukov
 *      @omoikane               Don Yang
 *      @SirWumpus              Anthony Howe
 *      @tcort                  Thomas Cort
 *      @vog                    Volker Diels-Grabsch
 *
 * Copyright (c) 2021-2026 by Landon Curt Noll and Cody Boone Ferguson.
 * All Rights Reserved.
 *
 * Permission to use, copy, modify, and distribute this software and
 * its documentation for any purpose and without fee is hereby granted,
 * provided that the above copyright, this permission notice and text
 * this comment, and the disclaimer below appear in all of the following:
 *
 *       supporting documentation
 *       source copies
 *       source works derived from this source
 *       binaries derived from this source or from derived source
 *
 * THE AUTHORS DISCLAIM ALL WARRANTIES WITH REGARD TO THIS SOFTWARE, INCLUDING
 * ALL IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE
 * AUTHORS BE LIABLE FOR ANY SPECIAL, INDIRECT OR CONSEQUENTIAL DAMAGES OR ANY
 * DAMAGES WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN
 * ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF OR IN
 * CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.
 *
 * Most of these tools were co-developed in 2021-2025 by Cody Boone Ferguson and
 * Landon Curt Noll:
 *
 *  @xexyl
 *      https://xexyl.net               Cody Boone Ferguson
 *      https://ioccc.xexyl.net
 * and:
 *      chongo (Landon Curt Noll, http://www.isthe.com/chongo/index.html) /\oo/\
 *
 * and a few tools were developed by Cody and the rest by Landon, with the
 * exception of iocccsize, which was developed by Anthony C Howe.
 *
 * "Because sometimes even the IOCCC Judges need some help." :-)
 *
 * Share and enjoy! :-)
 *     --  Sirius Cybernetics Corporation Complaints Division, JSON spec department. :-)
 */


#if !defined(INCLUDE_VERSION_H)
#    define  INCLUDE_VERSION_H


/*
 * official mkiocccentry repo release
 *
 * NOTE: This should match the latest Release string in CHANGES.md
 */
#define MKIOCCCENTRY_REPO_VERSION "2.12.19 2026-12-16"	/* special release format: major.minor[.patch] YYYY-MM-DD */

/*
 * official soup version (aka recipe :-) )
 */
#define SOUP_VERSION "2.4.14 2026-12-16"		/* format: major.minor[.patch] YYYY-MM-DD */

/*
 * official iocccsize version
 */
#define IOCCCSIZE_VERSION "29.1.1 2026-12-09"	/* format: major.minor[.patch] YYYY-MM-DD */
#if 0 /* change for IOCCC31 */
#define MIN_IOCCCSIZE_VERSION IOCCCSIZE_VERSION
#else
#define MIN_IOCCCSIZE_VERSION "29.1.0 2025-11-18"   /* freeze for IOCCC30 */
#endif

/*
 * official mkiocccentry versions (mkiocccentry itself and answers)
 */
#define MKIOCCCENTRY_VERSION "2.5.5 2026-12-14"	/* format: major.minor[.patch] YYYY-MM-DD */
#if 0 /* change for IOCCC31 */
#define MIN_MKIOCCCENTRY_VERSION MKIOCCCENTRY_VERSION
#else
#define MIN_MKIOCCCENTRY_VERSION "2.5.1 2026-11-18" /* freeze for IOCCC30 */
#endif
#define MKIOCCCENTRY_ANSWERS_VERSION "MKIOCCCENTRY_ANSWERS_IOCCC-1.0" /* answers file version */
#define MKIOCCCENTRY_ANSWERS_EOF "ANSWERS_EOF" /* answers file EOF marker */

/*
 * official location version
 */
#define LOCATION_VERSION "2.0.1 2026-12-09"	/* format: major.minor[.patch] YYYY-MM-DD */

/*
 * Version of info for JSON the .info.json file.
 */
#define INFO_VERSION "1.19 2025-11-03"		/* format: major.minor[.patch] YYYY-MM-DD */
#if 0 /* change for IOCCC31 */
#define MIN_INFO_VERSION INFO_VERSION
#else
#define MIN_INFO_VERSION "1.19 2025-11-03"	/* freeze for IOCCC30 */
#endif

/*
 * Version of info for JSON the .auth.json file.
 */
#define AUTH_VERSION "1.24 2025-08-28"		/* format: major.minor[.patch] YYYY-MM-DD */
#if 0 /* change for IOCCC31 */
#define MIN_AUTH_VERSION AUTH_VERSION
#else
#define MIN_AUTH_VERSION "1.24 2025-08-28"	/* freeze for IOCCC30 */
#endif

/*
 * official fnamchk version
 */
#define FNAMCHK_VERSION "2.3.1 2026-12-16"	/* format: major.minor[.patch] YYYY-MM-DD */
#if 0 /* change for IOCCC31 */
#define MIN_FNAMCHK_VERSION FNAMCHK_VERSION
#else
#define MIN_FNAMCHK_VERSION "2.3.0 2026-10-06"	/* freeze for IOCCC30 */
#endif

/*
 * official txzchk version
 */
#define TXZCHK_VERSION "2.2.3 2026-12-16"	/* format: major.minor[.patch] YYYY-MM-DD */
#if 0 /* change for IOCCC31 */
#define MIN_TXZCHK_VERSION TXZCHK_VERSION
#else
#define MIN_TXZCHK_VERSION "2.2.1 2026-12-01"	/* freeze for IOCCC30 */
#endif

/*
 * official chkentry version
 */
#define CHKENTRY_VERSION "2.4.5 2026-12-16"	/* format: major.minor[.patch] YYYY-MM-DD */
#if 0 /* change for IOCCC31 */
#define MIN_CHKENTRY_VERSION CHKENTRY_VERSION
#else
#define MIN_CHKENTRY_VERSION "2.4.1 2026-11-18"	/* freeze for IOCCC30 */
#endif

/*
 * official chksubmit version
 */
#define CHKSUBMIT_VERSION "2.2.1 2026-11-18"	/* format: major.minor[.patch] YYYY-MM-DD */
#if 0 /* change for IOCCC31 */
#define MIN_CHKSUBMIT_VERSION CHKSUBMIT_VERSION
#else
#define MIN_CHKSUBMIT_VERSION "2.2.1 2026-11-18"    /* freeze for IOCCC30 */
#endif

/*
 * Version of info for JSON the .entry.json files.
 */
#define ENTRY_VERSION "1.2 2024-09-25"		/* format: major.minor[.patch] YYYY-MM-DD */
#if 0 /* change for IOCCC31 */
#define MIN_ENTRY_VERSION ENTRY_VERSION
#else
#define MIN_ENTRY_VERSION "1.2 2024-09-25"    /* freeze for IOCCC30 */
#endif

/*
 * Version of info for JSON the author_handle.json files.
 */
#define AUTHOR_VERSION "1.1 2024-02-11"		/* format: major.minor[.patch] YYYY-MM-DD */
#if 0 /* change for IOCCC31 */
#define MIN_AUTHOR_VERSION AUTHOR_VERSION
#else
#define MIN_AUTHOR_VERSION "1.1 2024-02-11"    /* freeze for IOCCC30 */
#endif

/*
 * test_file_util - test common utility functions for file operations
 */
#define FILE_UTIL_TEST_VERSION "2.2.0 2025-11-18" /* version format: major.minor[.patch] YYYY-MM-DD */

 /*
  * try_fts_walk - walk a directory tree using one of the static walk_rule sets
  */
#define TRY_FTS_WALK_VERSION "2.0.0 2025-11-18"	/* version format: major.minor[.patch] YYYY-MM-DD */

 /*
  * try_walk_set - try using one of the static walk_rule sets
  */
#define TRY_WALK_SET_VERSION "2.0.0 2025-11-18"	/* version format: major.minor[.patch] YYYY-MM-DD */


/*
 * debug version
 *
 * Because the dbg is a self contained system, we cannot define DBG_VERSION here.
 * See dbg/dbg.h for the DBG_VERSION value.
 */


/*
 * dynamic array versions
 *
 * Because the dynamic array is a self contained system, we cannot define
 * DYN_ALLOC_VERSION here. See dyn_array/dyn_array.h for the DYN_ALLOC_VERSION
 * value.
 *
 * Because the dynamic array is a self contained system, we cannot define
 * DYN_TEST_VERSION here. See dyn_test.h for the DYN_TEST_VERSION value.
 */


/*
 * pr version
 *
 * Because the pr is a self contained system, we cannot define PR_VERSION here.
 * See pr/pr.h for the PR_VERSION value.
 */


/*
 * cpath version
 *
 * Because the pr is a self contained system, we cannot define CPATH_VERSION here.
 * See cpath/cpath.h for the CPATH_VERSION value.
 */


/*
 * jparse versions
 *
 * Because the JSON parser jparse is a self contained system, we cannot define
 * its versions here. See jparse/version.h and the respective header files for
 * each tool under jparse/ as well.
 */

#endif /* INCLUDE_VERSION_H */
