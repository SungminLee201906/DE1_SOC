#ifndef AXIS_BRIDGE_H
#define AXIS_BRIDGE_H

#include <stdint.h>
#include <stdbool.h>

/** @brief Return status for all axis_bridge driver functions. */
typedef enum {
    AXIS_OK = 0,        /**< Success */
    AXIS_ERR_PARAM,     /**< Invalid argument (e.g. seed == 0) */
    AXIS_ERR_TIMEOUT    /**< Hardware did not respond in time */
} axis_status_t;

/* Shared (both sides) */

/**
 * @brief Tell the driver where the WR and RD register blocks are.
 *
 * Must be called once before any other axis_* function. Only stores the
 * two base addresses; does not touch the hardware.
 * On the board pass the Platform Designer addresses from system.h;
 * in host unit tests pass the address of fake register structs.
 *
 * @param wr_base  Base address of the WR register block.
 * @param rd_base  Base address of the RD register block.
 *
 * @return AXIS_OK on success,
 *         AXIS_ERR_PARAM if either address is 0 (nothing is stored).
 */
axis_status_t axis_init(uintptr_t wr_base, uintptr_t rd_base);

/**
 * @brief Set the LFSR seed for both the generator and the checker.
 *
 * Writes the same value to WR SEED and RD SEED, then soft-resets both
 * sides so the new seed is loaded into both LFSRs. The soft reset also
 * clears SENT_COUNT, WORD_COUNT, ERR_COUNT and STATUS.ERROR_SEEN.
 *
 * @param seed  LFSR seed, 1..255 (0 would lock up the LFSR).
 *
 * @return AXIS_OK if the seed was written,
 *         AXIS_ERR_PARAM if seed == 0 (nothing is written).
 */
axis_status_t axis_set_seed(uint8_t seed);

/* WR CTRL register functions */

/**
 * @brief Enable or disable the write-side LFSR generator.
 *
 * Changes only the EN bit of WR CTRL (read-modify-write);
 * other CTRL bits are left unchanged.
 *
 * @param enable  true = start generating, false = stop.
 */
void axis_wr_enable(bool enable);

/**
 * @brief Pulse the write-side soft reset (SRST = 1, then 0).
 *
 * Resets the write datapath only; register values (SEED, THROTTLE) are kept.
 * Also clears SENT_COUNT and loads the current SEED into the generator LFSR.
 */
void axis_wr_soft_reset(void);

/**
 * @brief Inject one corrupted word into the stream (self-clearing bit).
 */
void axis_wr_inject_error(void);

/**
 * @brief Clear SENT_COUNT (self-clearing pulse bit).
 */
void axis_wr_clear_counters(void);

/**
 * @brief Set the write-side generator throttle.
 *
 * A word is sent on a cycle only when the random gap value >= throttle.
 * 0 = full speed, 128 ~ half speed, 255 ~ almost stopped.
 *
 * @param throttle  Pause rate, 0..255.
 */
void axis_wr_set_throttle(uint8_t throttle);

/**
 * @brief Read the number of words sent by the generator.
 *
 * @return Current SENT_COUNT value.
 */
uint32_t axis_wr_get_sent_count(void);

/* RD CTRL register functions */

/**
 * @brief Enable or disable the read-side LFSR checker.
 *
 * Changes only the EN bit of RD CTRL (read-modify-write);
 * other CTRL bits are left unchanged.
 *
 * @param enable  true = start checking, false = stop.
 */
void axis_rd_enable(bool enable);

/**
 * @brief Pulse the read-side soft reset (SRST = 1, then 0).
 *
 * Resets the read datapath only; register values (SEED, THROTTLE) are kept.
 * Also clears WORD_COUNT, ERR_COUNT, STATUS.ERROR_SEEN and loads the
 * current SEED into the checker LFSR.
 */
void axis_rd_soft_reset(void);

/**
 * @brief Clear WORD_COUNT, ERR_COUNT and STATUS.ERROR_SEEN (self-clearing pulse bit).
 */
void axis_rd_clear_counters(void);

/**
 * @brief Set the read-side checker throttle (backpressure).
 *
 * The checker accepts a word on a cycle only when the random gap value >= throttle.
 * 0 = full speed, 128 ~ half speed, 255 ~ almost stopped.
 *
 * @param throttle  Backpressure rate, 0..255.
 */
void axis_rd_set_throttle(uint8_t throttle);

/* RD status and counter getters */

/**
 * @brief Check whether the checker has seen at least one mismatch.
 *
 * Sticky flag; cleared only by axis_rd_clear_counters(), axis_rd_soft_reset() or hard reset.
 *
 * @return true if STATUS.ERROR_SEEN is set, false otherwise.
 */
bool axis_rd_is_error_seen(void);

/**
 * @brief Read the number of words received by the checker.
 *
 * @return Current WORD_COUNT value.
 */
uint32_t axis_rd_get_word_count(void);

/**
 * @brief Read the number of mismatched words seen by the checker.
 *
 * @return Current ERR_COUNT value.
 */
uint32_t axis_rd_get_err_count(void);

/**
 * @brief Wait until the checker has received at least target_words words.
 *
 * Polls WORD_COUNT in a loop. Gives up after max_polls reads so a dead or
 * unprogrammed FPGA cannot hang the program.
 *
 * @param target_words  Number of words to wait for.
 * @param max_polls     Maximum number of WORD_COUNT reads before giving up.
 *
 * @return AXIS_OK if WORD_COUNT reached target_words,
 *         AXIS_ERR_TIMEOUT if max_polls reads passed first.
 */
axis_status_t axis_rd_wait_words(uint32_t target_words, uint32_t max_polls);


#endif
