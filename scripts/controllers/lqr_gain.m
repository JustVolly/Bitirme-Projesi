clc;
Ixx = 4.856e-3;
Iyy = 4.856e-3;
Izz = 8.801e-3;

Iyy_arm  = 0.009;
Iyy_load = 0.01512;
hold_nom = 1;

Iyy_tot = Iyy + Iyy_arm + Iyy_load*hold_nom;

A_att = [0 1 0 0 0 0;
         0 0 0 0 0 0;
         0 0 0 1 0 0;
         0 0 0 0 0 0;
         0 0 0 0 0 1;
         0 0 0 0 0 0];

B_att = [0         0         0;
         1/Ixx     0         0;
         0         0         0;
         0         1/Iyy_tot 0;
         0         0         0;
         0         0         1/Izz];

Q_att = diag([1000000 10 1000000 10 3100 10]);
R_att = diag([0.1 0.1 0.1]);

K_att = lqr(A_att,B_att,Q_att,R_att);


A_xyz = [0 1 0 0 0 0;
         0 0 0 0 0 0;
         0 0 0 1 0 0;
         0 0 0 0 0 0;
         0 0 0 0 0 1;
         0 0 0 0 0 0];

B_xyz = [0 0 0;
         1 0 0;
         0 0 0;
         0 1 0;
         0 0 0;
         0 0 1];

Q_xyz = diag([8 24 8 24 8 24]);
R_xyz = diag([0.9 0.9 0.9]);

Kxyz = lqr(A_xyz,B_xyz,Q_xyz,R_xyz);

beta = 0.1;

I_arm = 0.009;
I_load = 0.01512;
I_tot = I_arm + I_load;   % veya hold’lu hali

A = [0 1;
     0 -beta/I_tot];

B = [0;
     1/I_tot];

Q = diag([100 10]);
R = 1;

K_arm = lqr(A,B,Q,R);