/*
 * test_entry_util - test entry utility functions
 *
 * Copyright (c) 2026 by Landon Curt Noll. All rights reserved.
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
 * ALL IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL
 * THE AUTHORS BE LIABLE FOR ANY SPECIAL, INDIRECT OR CONSEQUENTIAL DAMAGES OR
 * ANY DAMAGES WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER
 * IN AN ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT
 * OF OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.
 */

#include <stdio.h>
#include <string.h>

#include "../soup/entry_util.h"
#include "../soup/limit_ioccc.h"

/*
 * check_contest_id	- perform contest ID test
 *
 * given:
 *	id		- string to validate string as a contest ID
 *	expected	= true ==> id must be a valid contest ID, false ==> id not a contest ID
 *
 * returns:
 *	true ==> test was successful
 *	false ==> test was NOT successful
 */
static bool
check_contest_id(char const *id, bool expected)
{
    char *id_copy;	    /* modifiable copy of id */

    /* firewall - paranoia */
    if (id == NULL) {
	return false;
    }

    /*
     * validate via the test_IOCCC_contest_id() from soup/entry_util.c
     */
    if (test_IOCCC_contest_id(id) != expected) {
	fprintf(stderr, "test_entry_util: unexpected test_IOCCC_contest_id result for: %s\n", id);
	return false;
    }

    /*
     * duplicate the id
     */
    id_copy = strdup(id);
    if (id_copy == NULL) {
	return false;
    }

    /*
     * validate via the valid_contest_id() from soup/entry_util.c
     *
     * NOTE: The valid_contest_id() can modify the id, so we need to pass the modifiable copy of the id
     */
    if (valid_contest_id(id_copy) != expected) {
	fprintf(stderr, "test_entry_util: unexpected valid_contest_id result for: %s\n", id);
	free(id_copy);
	return false;
    }
    free(id_copy);

    return true;
}


int
main(void)
{
    /*
     * strings to UUID test
     */

    /* valid UUID and contest ID */
    static char const valid_uuid[] = "12345678-1234-4ABC-8DEF-1234567890AB";

    /* valid UUID but invalid contest ID */
    static char const wrong_version[] = "12345678-1234-5ABC-8DEF-1234567890AB";
    static char const wrong_variant[] = "12345678-1234-4ABC-CDEF-1234567890AB";

    /* lots of various invalid UUIDs and thus invalid contest IDs */
    static char const * const invalid_uuids[] = {
	"0x4007E1-+14D-4EF7-8225-BF960F3BFC18",	 "0x345678-1234-4abc-8def-1234567890ab",
	"0x12345678-234-4abc-8def-1234567890ab", "12345678-0x234-4abc-8def-1234567890ab",
	"12345678-234-0x4abc-8def-1234567890ab", "12345678-234-4abc-0x8def-1234567890ab",
	"12345678-234-4abc-8def-0x1234567890ab", "12345678-+234-4abc-8def-1234567890ab",
	"12345678-234-+4abc-8def-1234567890ab",  "12345678-234-4abc-+8def-1234567890ab",
	"12345678-234-4abc-8def-+1234567890ab",  "1234567-81234-4abc-8def-1234567890ab",
	"12345678-123-44abc-8def-1234567890ab",  "12345678-1234-4ab-c8def-1234567890ab",
	"12345678-1234-4abc-8de-f1234567890ab",  "12345678-1234-5ABC-8DEF-1234567890AB",
	"12345678-1234-4ABC-CDEF-1234567890AB",  "+12345678-1234-4ABC-8DEF-1234567890AB",
	"12345678+1234-4ABC-8DEF-1234567890AB",  "12345678-1234+4ABC-8DEF-1234567890AB",
	"12345678-1234-4ABC+8DEF-1234567890AB",  "12345678-1234-4ABC-8DEF+1234567890AB",
	"0x345678-1234-4ABC-8DEF-1234567890AB",  "12345678-0x34-4ABC-8DEF-1234567890AB",
	"12345678-1234-0xBC-8DEF-1234567890AB",  "12345678-1234-4ABC-0xEF-1234567890AB",
	"12345678-1234-4ABC-8DEF-0x34567890AB",  "123456789-1234-4ABC-8DEF-1234567890AB",
	"12345678-12345-4ABC-8DEF-1234567890AB", "12345678-1234-4ABCD-8DEF-1234567890AB",
	"12345678-1234-4ABC-8DEF0-1234567890AB", "12345678-1234-4ABC-8DEF-1234567890ABC",
	"2345678-1234-4ABC-8DEF-1234567890AB",   "2345678-234-4ABC-8DEF-1234567890AB",
	"2345678-234-ABC-8DEF-1234567890AB",     "2345678-234-ABC-DEF-1234567890AB",
	"2345678-234-ABC-DEF-234567890AB",       "345678-234-ABC-DEF-234567890AB",
	"345678-34-ABC-DEF-234567890AB",         "345678-34-BC-DEF-234567890AB",
	"345678-34-BC-EF-234567890AB",           "345678-34-BC-EF-34567890AB",
	"45678-34-BC-EF-34567890AB",             "45678-4-BC-EF-34567890AB",
	"45678-4-C-EF-34567890AB",               "45678-4-C-F-34567890AB",
	"45678-4-C-F-4567890AB",
	"45678-4-C-F-567890AB", "5678-4-C-F-567890AB", "5678-4-C-F-67890AB",
	"678-4-C-F-67890AB",    "678-4-C-F-7890AB",    "78-4-C-F-7890AB",
	"78-4-C-F-890AB",       "8-4-C-F-890AB",       "8-4-C-F-90AB",
	"8-4-C-F-0AB",          "8-4-C-F-AB",          "8-4-C-F-B",
	"8-4-C-F-B",            "-4-C-F-B",            "--C-F-B",
	"---F-B",               "----B",              "----",
    };
    size_t i;

    /*
     * verify that check_contest_id() will reject bogus contest IDs
     */
    if (!check_contest_id("test", true) || !check_contest_id(valid_uuid, true)) {
	return 1;
    }

    /*
     * validate the test_UUID_format() function
     */
    if (!test_UUID_format(wrong_version) ||
	!test_UUID_format(wrong_variant)) {
	fprintf(stderr, "test_entry_util: syntax-only validation rejected a UUID layout\n");
	return 1;
    }


    /*
     * verify that the invalid_uuids[] array are all invalid contest IDs
     */
    for (i = 0; i < sizeof(invalid_uuids) / sizeof(invalid_uuids[0]); ++i) {
	if (!check_contest_id(invalid_uuids[i], false)) {
	    return 1;
	}
    }

    /*
     * All Done!!! All Done!!! -- Jessica Noll, Age 2
     */
    return 0;
}
