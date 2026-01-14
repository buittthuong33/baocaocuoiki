#include <stdint.h>
#include <stdio.h>
#include "xil_io.h"
#include "xparameters.h"
#include "sleep.h"

#define SERIAL_BASE XPAR_SERIAL_IP_0_S00_AXI_BASEADDR

// Register offsets (matching VHDL slv_reg assignments)
#define REG_CTRL     0x00  // slv_reg0: bit0 = start, bit1 = clear done
#define REG_PT_LOW   0x04  // slv_reg1: plaintext[31:0]
#define REG_PT_HIGH  0x08  // slv_reg2: plaintext[63:32]
#define REG_KEY0     0x0C  // slv_reg3: key[31:0]
#define REG_KEY1     0x10  // slv_reg4: key[63:32]
#define REG_KEY2     0x14  // slv_reg5: key[79:64] in bits [15:0]
#define REG_STATUS   0x18  // slv_reg6: bit0 = done flag
#define REG_CT_LOW   0x1C  // slv_reg7: ciphertext[31:0]
#define REG_CT_HIGH  0x20  // slv_reg8: ciphertext[63:32]

// AXI helper functions
static inline void axi_write(uint32_t offset, uint32_t value) {
    Xil_Out32(SERIAL_BASE + offset, value);
}

static inline uint32_t axi_read(uint32_t offset) {
    return Xil_In32(SERIAL_BASE + offset);
}

// PRESENT encryption function
void present_encrypt(
    uint32_t pt_low, uint32_t pt_high,
    uint32_t key0, uint32_t key1, uint32_t key2,
    uint32_t *ct_low, uint32_t *ct_high
) {
    uint32_t status;
    int timeout = 0;

    printf("\n=== PRESENT Encryption ===\n");
    printf("Plaintext : 0x%08lX%08lX\n",
           (unsigned long)pt_high,
           (unsigned long)pt_low);
    printf("Key       : 0x%04lX%08lX%08lX\n",
           (unsigned long)(key2 & 0xFFFF),
           (unsigned long)key1,
           (unsigned long)key0);

    // Step 1: Clear done flag
    axi_write(REG_CTRL, 0x02);
    usleep(10);
    axi_write(REG_CTRL, 0x00);
    usleep(10);

    // Step 2: Write plaintext
    axi_write(REG_PT_LOW,  pt_low);
    axi_write(REG_PT_HIGH, pt_high);

    // Step 3: Write key (80-bit)
    axi_write(REG_KEY0, key0);
    axi_write(REG_KEY1, key1);
    axi_write(REG_KEY2, key2);

    // Step 4: Start encryption
    axi_write(REG_CTRL, 0x01);
    printf("Core started...\n");

    // Step 5: Poll done flag
    while (timeout < 10000) {
        status = axi_read(REG_STATUS);
        if (status & 0x01) {
            printf("Core done detected (poll cycles: %d)\n", timeout);
            break;
        }
        timeout++;
        usleep(1);
    }

    if (timeout >= 10000) {
        printf("ERROR: Timeout waiting for done flag!\n");
        *ct_low  = 0xDEADBEEF;
        *ct_high = 0xDEADBEEF;
        return;
    }

    // Step 6: Read ciphertext
    *ct_low  = axi_read(REG_CT_LOW);
    *ct_high = axi_read(REG_CT_HIGH);

    printf("Ciphertext: 0x%08lX%08lX\n",
           (unsigned long)*ct_high,
           (unsigned long)*ct_low);

    // Step 7: Clear start & done
    axi_write(REG_CTRL, 0x02);
    usleep(10);
    axi_write(REG_CTRL, 0x00);
}

int main() {
    uint32_t ct_low, ct_high;

    printf("\n========================================\n");
    printf("  PRESENT-80 Serial Core Test\n");
    printf("========================================\n");

    // Test vector 1
    printf("\n--- Test 1 ---\n");
    present_encrypt(
        0x00000000, 0x00000000,
        0x00000000, 0x00000000, 0x0000,
        &ct_low, &ct_high
    );

    // Test vector 2
    printf("\n--- Test 2 ---\n");
    present_encrypt(
        0x00000000, 0x00000000,
        0xFFFFFFFF, 0xFFFFFFFF, 0xFFFF,
        &ct_low, &ct_high
    );

    // Test vector 3
    printf("\n--- Test 3 ---\n");
    present_encrypt(
        0xFFFFFFFF, 0xFFFFFFFF,
        0x00000000, 0x00000000, 0x0000,
        &ct_low, &ct_high
    );

    // Test vector 4
    printf("\n--- Test 4 ---\n");
    present_encrypt(
        0xFFFFFFFF, 0xFFFFFFFF,
        0xFFFFFFFF, 0xFFFFFFFF, 0xFFFF,
        &ct_low, &ct_high
    );

    printf("\n========================================\n");
    printf("  Test complete!\n");
    printf("========================================\n");

    return 0;
}
