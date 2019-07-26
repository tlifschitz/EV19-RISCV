package FractalPackage is

	subtype FractalType_t is INTEGER range 0 to 2;
 	constant MANDELBROT : FractalType_t := 0;
 	constant SOFIA 		: FractalType_t := 1;
 	constant SAHKAMICO 	: FractalType_t := 2;
	--type FractalType_t is (MANDELBROT, SOFIA, SAHKAMICO);

end package FractalPackage;
 
-- Package Body Section
package body FractalPackage is

 
end package body FractalPackage;