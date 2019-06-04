#include "altera_avalon_pio_regs.h"
#include "altera_up_avalon_rs232.h"
#include "altera_up_avalon_rs232_regs.h"

#define APP_ADDRESS (0x00000000)
#define ETX_CHAR (0x04)

void main()
{
	int rFIFO_Count = 0;
	int rxData = 0;
	int error = 0;

	alt_up_rs232_dev * rs232_dev;
	rs232_dev = alt_up_rs232_open_dev("/dev/rs232_0");

	if(rs232_dev != NULL)
	{
		alt_up_rs232_disable_read_interrupt(rs232_dev);
		rFIFO_Count = alt_up_rs232_get_used_space_in_read_FIFO(rs232_dev);
		int offset = 0
		while(rFIFO_Count > 0 && rxData != ETX_CHAR  && error == 0)
		{
			alt_up_rs232_read_data(rs232_dev, &rxData, &error);
			*(APP_ADDRESS + offset) = rxData;	// Revisar problemas accediendo por byte
															// Se optimizaría si se arma words de 32bit antes de guardar a memoria??
			offset += 1;								// El offset habría que cambiarlo
			rFIFO_Count = alt_up_rs232_get_used_space_in_read_FIFO(rs232_dev);
		}
		// hace falta un JAL 0, 0 al final de cualquier programa para que loopee el main?

	}

}