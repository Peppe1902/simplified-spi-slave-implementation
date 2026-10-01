import spidev

spi = spidev.SpiDev()
spi.open(0, 0)

spi.max_speed_hz = 1_000_000
spi.mode = 0b00
spi.bits_per_word = 8

tx_value = 0xA5
rx_byte = spi.xfer2([tx_value])

print(f"Inviato:  0x{tx_value:02X} ({tx_value:08b})")
print(f"Ricevuto: 0x{rx_byte[0]:02X} ({rx_byte[0]:08b})")

if rx_byte[0] == 0x37:
    print("OK: slave ha risposto con 0x37")
else:
    print(f"ERRORE: atteso 0x37, ricevuto 0x{rx_byte[0]:02X}")

spi.close()


