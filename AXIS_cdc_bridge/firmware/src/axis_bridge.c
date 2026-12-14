/**
 * @file axis_bridge.c
 * @brief Driver for the axis_cdc_bridge WR/RD register blocks.
 */
#include <stddef.h>
#include "axis_bridge.h"
#include "axis_regs.h"

/* Register block pointers; set by axis_init(), private to this file. */
static volatile wr_regs_t *wr = NULL;
static volatile rd_regs_t *rd = NULL;

axis_status_t axis_init(uintptr_t wr_base, uintptr_t rd_base)
{
    if ((wr_base == 0U) || (rd_base == 0U)) {
        return AXIS_ERR_PARAM;
    }

    wr = (volatile wr_regs_t *)wr_base;
    rd = (volatile rd_regs_t *)rd_base;
    return AXIS_OK;
}

axis_status_t axis_set_seed(uint8_t seed)
{
    if (seed == 0U) {
        return AXIS_ERR_PARAM;
    }
    wr->SEED = ((uint32_t)seed << WR_SEED_VALUE_POS) & WR_SEED_VALUE_MASK;
    rd->SEED = ((uint32_t)seed << RD_SEED_VALUE_POS) & RD_SEED_VALUE_MASK;
    axis_rd_soft_reset();
    axis_wr_soft_reset();
    return AXIS_OK;
}

void axis_wr_enable(bool enable)
{
    if (enable) {
        wr->CTRL |= WR_CTRL_EN_MASK;
    } else {
        wr->CTRL &= ~WR_CTRL_EN_MASK;
    }
}

void axis_wr_soft_reset(void)
{
    wr->CTRL |= WR_CTRL_SRST_MASK;
    wr->CTRL &= ~WR_CTRL_SRST_MASK;
}

void axis_wr_inject_error(void)
{
    wr->CTRL |= WR_CTRL_INJECT_ERROR_MASK;
}

void axis_wr_clear_counters(void)
{
    wr->CTRL |= WR_CTRL_COUNTER_CLEAR_MASK;
}

void axis_wr_set_throttle(uint8_t throttle)
{
    wr->THROTTLE = ((uint32_t)throttle << WR_THROTTLE_VALUE_POS) & WR_THROTTLE_VALUE_MASK;
}

uint32_t axis_wr_get_sent_count(void)
{
    return wr->SENT_COUNT;
}

void axis_rd_enable(bool enable)
{
    if (enable) {
        rd->CTRL |= RD_CTRL_EN_MASK;
    } else {
        rd->CTRL &= ~RD_CTRL_EN_MASK;
    }
}

void axis_rd_soft_reset(void)
{
    rd->CTRL |= RD_CTRL_SRST_MASK;
    rd->CTRL &= ~RD_CTRL_SRST_MASK;
}

void axis_rd_clear_counters(void)
{
    rd->CTRL |= RD_CTRL_COUNTER_CLEAR_MASK;
}

void axis_rd_set_throttle(uint8_t throttle)
{
    rd->THROTTLE = ((uint32_t)throttle << RD_THROTTLE_VALUE_POS) & RD_THROTTLE_VALUE_MASK;
}

uint32_t axis_rd_get_word_count(void)
{
    return rd->WORD_COUNT;
}

bool axis_rd_is_error_seen(void)
{
    return (rd->STATUS & RD_STATUS_ERROR_SEEN_MASK) != 0U;
}

uint32_t axis_rd_get_err_count(void)
{
    return rd->ERR_COUNT;
}

axis_status_t axis_rd_wait_words(uint32_t target_words, uint32_t max_polls)
{
    uint32_t polls = 0U;
    while (polls < max_polls) {
        if (rd->WORD_COUNT >= target_words) {
            return AXIS_OK;
        }
        polls++;
    }
    return AXIS_ERR_TIMEOUT;
}
