N=16;
V_FPGA=3.3;
V_VGA = 0.7;
syms R n
eqn= symsum(75/(75+2^n*R),n,0,N-1)==V_VGA/V_FPGA;
R = solve(eqn,R);
R=R(1);


NUMS = dec2bin(0:2^N-1)-'0';

V = zeros(1,size(NUMS,1));

for i=1:size(NUMS,1)
    for j=1:size(NUMS,2)
        V(i) = V(i)+NUMS(i,j)*V_FPGA*75/(75+2^(j-1)*R);
    end
end

plot(linspace(0,2^N-1,2^N),V,'o','color','red')
hold on;
plot(linspace(0,2^N-1,2^N),linspace(0,2^N-1,2^N)./(2^N-1).*V_VGA)