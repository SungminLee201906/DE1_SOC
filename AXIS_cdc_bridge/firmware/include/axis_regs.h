#ifndef AXIS_REGS_H
#define AXIS_REGS_H
#include <stdint.h>
#include <stddef.h>   /* offsetof */

typedef struct {
    volatile       uint32_t CTRL;        /* 0x00, RW */
    volatile       uint32_t SEED;        /* 0x04, RW */
    volatile       uint32_t THROTTLE;    /* 0x08, RW */
    volatile const uint32_t SENT_COUNT;  /* 0x0C, RO */
}wr_regs_t;

typedef struct {
    volatile       uint32_t CTRL;        /* 0x00, RW */
    volatile       uint32_t SEED;        /* 0x04, RW */
    volatile       uint32_t THROTTLE;    /* 0x08, RW */
    volatile const uint32_t STATUS;      /* 0x0C, RO */
    volatile const uint32_t WORD_COUNT;  /* 0x10, RO */
    volatile const uint32_t ERR_COUNT;   /* 0x14, RO */
}rd_regs_t;

/* Register mapping and bit definitions */
/* WR_REGS */
#define WR_CTRL_EN_POS 0U
#define WR_CTRL_EN_MASK (1U << WR_CTRL_EN_POS)

#define WR_CTRL_SRST_POS 1U
#define WR_CTRL_SRST_MASK (1U << WR_CTRL_SRST_POS)

#define WR_CTRL_INJECT_ERROR_POS 2U                                    /* SC */
#define WR_CTRL_INJECT_ERROR_MASK (1U << WR_CTRL_INJECT_ERROR_POS)     /* SC */

#define WR_CTRL_COUNTER_CLEAR_POS 3U                                   /* SC */
#define WR_CTRL_COUNTER_CLEAR_MASK (1U << WR_CTRL_COUNTER_CLEAR_POS)  

#define WR_SEED_VALUE_POS 0U
#define WR_SEED_VALUE_MASK (0xFFU << WR_SEED_VALUE_POS)

#define WR_THROTTLE_VALUE_POS 0U
#define WR_THROTTLE_VALUE_MASK (0xFFU << WR_THROTTLE_VALUE_POS)

/* RD_REGS */
#define RD_CTRL_EN_POS 0U
#define RD_CTRL_EN_MASK (1U << RD_CTRL_EN_POS)

#define RD_CTRL_SRST_POS 1U
#define RD_CTRL_SRST_MASK (1U << RD_CTRL_SRST_POS)

#define RD_CTRL_COUNTER_CLEAR_POS 3U
#define RD_CTRL_COUNTER_CLEAR_MASK (1U << RD_CTRL_COUNTER_CLEAR_POS)

#define RD_SEED_VALUE_POS 0U
#define RD_SEED_VALUE_MASK (0xFFU << RD_SEED_VALUE_POS)

#define RD_THROTTLE_VALUE_POS 0U
#define RD_THROTTLE_VALUE_MASK (0xFFU << RD_THROTTLE_VALUE_POS)

#define RD_STATUS_ERROR_SEEN_POS 0U
#define RD_STATUS_ERROR_SEEN_MASK (1U << RD_STATUS_ERROR_SEEN_POS)

/* Compile-time checks: struct layout must match the RTL address map */
_Static_assert(offsetof(wr_regs_t, CTRL)       == 0x00U, "wr_regs_t.CTRL offset");
_Static_assert(offsetof(wr_regs_t, SEED)       == 0x04U, "wr_regs_t.SEED offset");
_Static_assert(offsetof(wr_regs_t, THROTTLE)   == 0x08U, "wr_regs_t.THROTTLE offset");
_Static_assert(offsetof(wr_regs_t, SENT_COUNT) == 0x0CU, "wr_regs_t.SENT_COUNT offset");
_Static_assert(sizeof(wr_regs_t)               == 0x10U, "wr_regs_t size");

_Static_assert(offsetof(rd_regs_t, CTRL)       == 0x00U, "rd_regs_t.CTRL offset");
_Static_assert(offsetof(rd_regs_t, SEED)       == 0x04U, "rd_regs_t.SEED offset");
_Static_assert(offsetof(rd_regs_t, THROTTLE)   == 0x08U, "rd_regs_t.THROTTLE offset");
_Static_assert(offsetof(rd_regs_t, STATUS)     == 0x0CU, "rd_regs_t.STATUS offset");
_Static_assert(offsetof(rd_regs_t, WORD_COUNT) == 0x10U, "rd_regs_t.WORD_COUNT offset");
_Static_assert(offsetof(rd_regs_t, ERR_COUNT)  == 0x14U, "rd_regs_t.ERR_COUNT offset");
_Static_assert(sizeof(rd_regs_t)               == 0x18U, "rd_regs_t size");


#endif
