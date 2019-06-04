#include "altera_up_avalon_de0_nano_adc.h"

unsigned int adcValue[2];

void main()
{
	char * const leds = (char * const)(0x8000);

	alt_up_de0_nano_adc_dev * adc_dev;
	adc_dev = alt_up_de0_nano_adc_open_dev("/dev/adc_0");

	if(adc_dev != NULL)
	{
		*leds = 0b01010101;
		alt_up_de0_nano_adc_auto_enable(adc_dev);
		while(1)
		{
			adcValue[0] = alt_up_de0_nano_adc_read(adc_dev, 0);
			adcValue[1] = alt_up_de0_nano_adc_read(adc_dev, 1);
			new i = 1000000;
			for(; i>0 ; i--);
		}
	}
	else
	{
		*leds = 0b10000000;
	}

	return;
}