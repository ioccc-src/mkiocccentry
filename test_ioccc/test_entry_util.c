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
    if (strcmp(id, "test") != 0 && test_UUID_format(id) != expected) {
	fprintf(stderr, "test_entry_util: unexpected test_UUID_format() result for: %s\n", id);
	return false;
    }

    /*
     * validate via the test_IOCCC_contest_id() from soup/entry_util.c
     */
    if (test_IOCCC_contest_id(id) != expected) {
	fprintf(stderr, "test_entry_util: unexpected test_IOCCC_contest_id() result for: %s\n", id);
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
	fprintf(stderr, "test_entry_util: unexpected valid_contest_id() result for: %s\n", id);
	free(id_copy);
	return false;
    }
    free(id_copy);

    return true;
}

/*
 * check_manifest_file_count	- perform manifest file count test
 *
 * given:
 *	manp			- pointer to struct manifest with file counts to sum
 *	count_expected		- expected number of files in struct manifest
 *
 * returns:
 *	true ==> test was successful
 *	false ==> test was NOT successful
 */
static bool
check_manifest_file_count(struct manifest *manp, intmax_t count_expected)
{

    bool ok;			/* was count successful? */
    intmax_t count_actual;	/* actual count of files in struct manifest */

    /*
     * firewall
     */
    if (manp == NULL) {
	return false;
    }

    ok = manifest_file_count(manp, &count_actual);
    if (ok == false) {
	fprintf(stderr, "check_manifest_file_count: failed to count files in manifest\n");
	return false;
    }

    if (count_expected != count_actual) {
	fprintf(stderr, "check_manifest_file_count: expected count [%jd] != actual count [%jd]\n", count_expected, count_actual);
	return false;
    }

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

    /* valid UUID, version not valid for contest ID */
    static char const * const invalid_version[] = {
	"f81d4fae-7dec-11d0-8765-00a0c91e6bf6", "3d6f1234-5678-3abc-9def-0123456789ab",
	"3aea5a63-f50b-5bf2-93b8-7e99df390f4d", "1ec9414c-232a-6b00-b3c8-9e6be84e015f",
	"018fafff-7f29-7cc4-8bfb-3f8d08c687d2", "00112233-4455-8677-8899-aabbccddeeff",
	"12345678-1234-5ABC-8DEF-1234567890AB",
    };

        /* valid UUID, variant not valid for contest ID */
    static char const * const invalid_variant[] = {
	"db6c7fa6-8089-4f6b-0788-eafbece49c8d", "6602462f-96f6-4109-12ef-51809e078f0a",
	"d35a9f0b-6b11-4b73-2278-8cb35fe54653", "6fc0b602-cf31-490c-36ff-2d861a09905f",
	"51ced060-3753-437c-4c07-b4c58976c07c", "e6539c1e-d523-432d-53b4-1e8e2595fe5c",
	"483d747d-d5cc-4d19-6a06-55492ead91ef", "94a304d5-0915-4e12-7215-a60306579ca7",
	"6ba9d5ef-c20d-45b9-c89c-8a669b2d970f", "8e0bced4-9f6d-4662-dc5a-50280170be10",
	"8e0bced4-9f6d-4662-ec5a-50280170be10", "8e0bced4-9f6d-4662-fc5a-50280170be10",
	"12345678-1234-4ABC-CDEF-1234567890AB",
    };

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

    /* sample manifests */
    struct manifest manifest_testcases[] = {
	{ 1, 1, 1, 1,  1,  1,  1,  1,  1,  1, NULL, NULL },
	{ 0, 0, 0, 0,  0,  0,  0,  0,  0,  0, NULL, NULL },
        { 0, 1, 1, 2,  3,  5,  8, 13, 21, 34, NULL, NULL },
	{ 2, 3, 5, 7, 11, 13, 17, 19, 23, 29, NULL, NULL },
    };
    /* expected sum of counts in each sample manifest */
    intmax_t expected_counts[] = { 10, 0, 88, 129 };
    /* parameter for manifest count tests */
    intmax_t count;

    /*
     * verify that check_contest_id() will reject bogus contest IDs
     */
    if (!check_contest_id("test", true) || !check_contest_id(valid_uuid, true)) {
	fprintf(stderr, "test_entry_util: failed to validate a test contest ID: test\n");
	return 1;
    }

    /*
     * verify that the invalid_version[] array are all invalid contest IDs
     */
    for (i = 0; i < sizeof(invalid_version) / sizeof(invalid_version[0]); ++i) {
	if (!check_contest_id(invalid_version[i], false)) {
	    fprintf(stderr, "test_entry_util: test_UUID_format failed to reject wrong UUID version: %s\n", invalid_version[i]);
	    return 1;
	}
    }

    /*
     * verify that the invalid_variant[] array are all invalid contest IDs
     */
    for (i = 0; i < sizeof(invalid_variant) / sizeof(invalid_variant[0]); ++i) {
	if (!check_contest_id(invalid_variant[i], false)) {
	    fprintf(stderr, "test_entry_util: test_UUID_format failed to reject wrong UUID variant: %s\n", invalid_variant[i]);
	    return 1;
	}
    }

    /*
     * verify that the invalid_uuids[] array are all invalid contest IDs
     */
    for (i = 0; i < sizeof(invalid_uuids) / sizeof(invalid_uuids[0]); ++i) {
	if (!check_contest_id(invalid_uuids[i], false)) {
	    fprintf(stderr, "test_entry_util: test_UUID_format failed to reject invalid UUID: %s\n", invalid_uuids[i]);
	    return 1;
	}
    }

   /*
    * test manifest_file_count()
    */

    /*
     * sanity check, inputs and expected outputs arrays are the same size
     */
    if (sizeof(manifest_testcases)/sizeof(manifest_testcases[0]) != sizeof(expected_counts)/sizeof(expected_counts[0])) {
	fprintf(stderr, "test_entry_util: number of manifest test cases != number of expected counts.\n");
	return 1;
    }

    /*
     * verify that manifest_file_count() fails if one or more arguments are NULL
     */
    if (manifest_file_count(NULL, NULL) || manifest_file_count(&manifest_testcases[0], NULL) || manifest_file_count(NULL, &count)) {
	fprintf(stderr, "test_entry_util: manifest_file_count() succeeded with a NULL argument where it should have failed.\n");
	return 1;
    }

    /*
     * verify that the sum of the file counts in each test case equals the expected count
     */
    for (i = 0; i < sizeof(manifest_testcases)/sizeof(manifest_testcases[0]); i++) {
	if (!check_manifest_file_count(&manifest_testcases[i], expected_counts[i])) {
	    fprintf(stderr, "test_entry_util: manifest_testcases[%jd] failed\n", i);
	    return 1;
	}
    }

    /*
     * All Done!!! All Done!!! -- Jessica Noll, Age 2
     */
    return 0;
}
