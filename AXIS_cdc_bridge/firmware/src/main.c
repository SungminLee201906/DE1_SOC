/**
 * @file main.c
 * @brief Self-test for the axis_cdc_bridge: run, check, inject error, check.
 */
#include <stdio.h>
#include "axis_bridge.h"

#define AXIS_WR_BASE  0x00011000U   /* placeholder until Phase 2 (system.h) */
#define AXIS_RD_BASE  0x00011020U   /* placeholder until Phase 2 (system.h) */
#define TEST_SEED     0x5AU
#define TEST_WORDS    1000U
#define MAX_POLLS     1000000U

int main(void)
{
    /* 1. Setup */
    if (axis_init(AXIS_WR_BASE, AXIS_RD_BASE) != AXIS_OK) {
        printf("FAIL: axis_init\n");
        return 1;
    }
    if (axis_set_seed(TEST_SEED) != AXIS_OK) {
        printf("FAIL: axis_set_seed\n");
        return 1;
    }   

    /* 2. Start generator and checker */
    axis_rd_enable(true);
    axis_wr_enable(true);

    /* 3. Run */
    if (axis_rd_wait_words(TEST_WORDS, MAX_POLLS) != AXIS_OK) {
        printf("FAIL: axis_rd_wait_words\n");
        return 1;
    }

    /* 4. Check 1 */
    if ((axis_rd_get_err_count() != 0U) || (axis_rd_is_error_seen())) {
        printf("FAIL: errors in clean run\n");
        return 1;
    }

    /* 5. Error Test */
    axis_wr_inject_error();
    if (axis_rd_wait_words(2U * TEST_WORDS, MAX_POLLS) != AXIS_OK) {
        printf("FAIL: timeout after inject\n");
        return 1;
    }
    if ((axis_rd_get_err_count() != 1U) || (!axis_rd_is_error_seen())) {
        printf("FAIL: no error seen after inject\n");
        return 1;
    }

    /* 5. Stop */
    axis_wr_enable(false);
    axis_rd_enable(false); 
    printf("PASS\n");

    return 0;
}