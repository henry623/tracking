a = 11;
disp(a);
b = 10;
for i = 1:10
    disp(a);
    a = b + i;
end
a = a + 0.1;
disp(a);