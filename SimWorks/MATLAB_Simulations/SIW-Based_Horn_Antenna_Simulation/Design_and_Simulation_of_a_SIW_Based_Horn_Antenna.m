%% Design and Simulation of a 10 GHz Substrate Integrated Waveguide (SIW)-Based Horn Antenna
% By Inesh Candade, Thanush U and prakhyath M Patel

clear;
clc;
close all;
tStart = tic;

set(groot,'DefaultFigureWindowStyle','normal');

%% 1. DESIGN PARAMETERS

mm = 1e-3;
c0 = 299792458;

f0 = 10e9;
Z0 = 50;

% Substrate
er   = 2.2;
tand = 0.0009;
h    = 3.175*mm;

% SIW and vias
a_eff = 13.5*mm;       
dvia  = 1.5*mm;         
svia  = 3.0*mm;        
mWall = 1.5*mm;        

% Probe feed
lb           = 10.0*mm; 
Lg           = 12.0*mm; 
feedDiameter = 1.5*mm;
viaModel     = 'square';

% Horn
Lhorn        = 50*mm;
Wap          = 52*mm;   
viaEndOffset = 1.5*mm;  

% Printed aperture transition 
nStrip = 4;
Lstrip = 5.5*mm;        
gStrip = 1.0*mm;        

% Dielectric margins
endMargin  = 1.5*mm;    
sideMargin = 1.5*mm;    

% Mesh and angular sampling
meshMaxEdge = 1.8*mm;
azStep = 5;             
elStep = 5;             
cutStep = 2;            
refSpan = 6;            
refStep = 1;

flatTopdB = 0.5;
plotRange = 30;        

% Project specifications 
specFreq    = 10e9;
specS11dB   = -15;         
specGaindBi = 8;            
specEtaRad  = 0.75;         
specBL      = 105*mm;       
specBW      = 60*mm;        
specEr      = 2.2;          
specTand    = 0.0009;       

%% 2. DERIVED DIMENSIONS AND DESIGN CALCULATIONS

lam0 = c0/f0;
lamd = lam0/sqrt(er);
k0   = 2*pi/lam0;
kd   = k0*sqrt(er);

a_siw = a_eff + dvia^2/(0.95*svia);     

fc10 = c0/(2*a_eff*sqrt(er));           
fc20 = 2*fc10;                          
fc30 = 3*fc10;

if f0 <= fc10 || f0 >= fc20
    error('f0 is outside the single-mode TE10 band of the SIW.');
end

beta = sqrt(kd^2 - (pi/a_eff)^2);       
lamg = 2*pi/beta;

xb  = mWall;                
xf  = xb + lb;             
xh  = xf + Lg;             
xap = xh + Lhorn;          

xStrip = xap + gStrip + Lstrip/2 + (0:nStrip-1)*(gStrip+Lstrip);
xLast  = xap + nStrip*(gStrip+Lstrip);

ys = a_siw/2 + mWall;       
ya = Wap/2 + mWall;       

BL = xLast + endMargin;
BW = 2*(ya + sideMargin);

% Horn flare and aperture phase error
thF  = atan((Wap/2 - a_siw/2)/Lhorn);
Lapx = Lhorn + (a_siw/2)/tan(thF);
dlt  = sqrt(Lapx^2 + (Wap/2)^2) - Lapx;

% Analytical starting estimate for strip pitch 
pitchEst = lam0/(2*(1+sqrt(er)));

% Initial design information 
initInfo = {};
initInfo{end+1} = '============================================';
initInfo{end+1} = '   SIW H-PLANE HORN | END-FIRE REDESIGN';
initInfo{end+1} = '============================================';
initInfo{end+1} = 'DESIGN PARAMETERS';
initInfo{end+1} = '--------------------------------------------';
initInfo{end+1} = sprintf('Operating Frequency      : %.2f GHz',f0/1e9);
initInfo{end+1} = sprintf('Reference Impedance      : %.0f Ohm',Z0);
initInfo{end+1} = sprintf('Substrate                : RT/Duroid 5880 (er %.2f, tand %.4f)',er,tand);
initInfo{end+1} = sprintf('Substrate Thickness      : %.3f mm',h/mm);
initInfo{end+1} = sprintf('Conductor                : Copper');
initInfo{end+1} = sprintf('Effective SIW Width      : %.2f mm',a_eff/mm);
initInfo{end+1} = sprintf('Via Diameter             : %.2f mm',dvia/mm);
initInfo{end+1} = sprintf('Via Pitch (maximum)      : %.2f mm',svia/mm);
initInfo{end+1} = sprintf('Copper Margin Past Vias  : %.2f mm',mWall/mm);
initInfo{end+1} = sprintf('Via / Feed Model         : %s',viaModel);
initInfo{end+1} = sprintf('Feed                     : vertical probe, %.2f mm diameter',feedDiameter/mm);
initInfo{end+1} = sprintf('Feed Position (x, y)     : %.2f, %.2f mm',xf/mm,0);
initInfo{end+1} = sprintf('Back Wall to Probe (lb)  : %.2f mm',lb/mm);
initInfo{end+1} = sprintf('Probe to Flare (Lg)      : %.2f mm',Lg/mm);
initInfo{end+1} = sprintf('Horn Length / Aperture   : %.1f / %.1f mm',Lhorn/mm,Wap/mm);
initInfo{end+1} = sprintf('Last Via Offset          : %.2f mm',viaEndOffset/mm);
initInfo{end+1} = sprintf('Number of Strips         : %d',nStrip);
initInfo{end+1} = sprintf('Strip Length             : %.2f mm',Lstrip/mm);
initInfo{end+1} = sprintf('Strip Gap                : %.2f mm',gStrip/mm);
initInfo{end+1} = sprintf('End / Side Margin        : %.2f / %.2f mm',endMargin/mm,sideMargin/mm);
initInfo{end+1} = sprintf('Board Dimensions         : %.1f x %.1f mm',BL/mm,BW/mm);
initInfo{end+1} = sprintf('Maximum Mesh Edge Length : %.2f mm',meshMaxEdge/mm);
initInfo{end+1} = '--------------------------------------------';
initInfo{end+1} = 'DERIVED ELECTROMAGNETIC VALUES';
initInfo{end+1} = '--------------------------------------------';
initInfo{end+1} = sprintf('Free-space wavelength    : %.3f mm',lam0/mm);
initInfo{end+1} = sprintf('Dielectric wavelength    : %.3f mm',lamd/mm);
initInfo{end+1} = sprintf('SIW effective / physical : %.3f / %.3f mm',a_eff/mm,a_siw/mm);
initInfo{end+1} = sprintf('Cutoff TE10/TE20/TE30    : %.2f / %.2f / %.2f GHz', ...
    fc10/1e9,fc20/1e9,fc30/1e9);
initInfo{end+1} = sprintf('Guided wavelength        : %.3f mm',lamg/mm);
initInfo{end+1} = sprintf('Back wall to probe       : %.3f lambda_g',lb/lamg);
initInfo{end+1} = sprintf('Probe to flare           : %.3f lambda_g',Lg/lamg);
initInfo{end+1} = sprintf('Flare Half-Angle         : %.2f deg',thF*180/pi);
initInfo{end+1} = sprintf('Aperture Phase Error     : %.3f lambda_d',dlt/lamd);
initInfo{end+1} = sprintf('Thickness h/lambda0      : %.3f',h/lam0);
initInfo{end+1} = sprintf('Strip pitch (used/estim.): %.2f / %.2f mm', ...
    (gStrip+Lstrip)/mm,pitchEst/mm);

%% 3. TOP CONDUCTOR GEOMETRY

Vhorn = [
    0,   -ys, 0;
    xh,  -ys, 0;
    xap, -ya, 0;
    xap,  ya, 0;
    xh,   ys, 0;
    0,    ys, 0
];

% Two separate but identical objects 
topMetal    = makeConductor(Vhorn,xStrip,Lstrip,2*ya);
bottomMetal = makeConductor(Vhorn,xStrip,Lstrip,2*ya);

%% 4. VIA LOCATIONS

xe = xap - viaEndOffset;
ye = a_siw/2 + (Wap/2 - a_siw/2)*(xe - xh)/Lhorn;

backWall = segmentPoints([xb,-a_siw/2],[xb,a_siw/2],svia);
straight = segmentPoints([xb, a_siw/2],[xh,a_siw/2],svia);
flare    = segmentPoints([xh, a_siw/2],[xe,ye],svia);

sideUp  = [straight(2:end,:); flare(2:end,:)];   
sideLow = [sideUp(:,1), -sideUp(:,2)];

viaXY = [backWall; sideUp; sideLow];
nVia  = size(viaXY,1);

%% 5. GEOMETRY VALIDATION

dims = [a_eff dvia svia mWall lb Lg Lhorn Wap Lstrip gStrip h ...
        feedDiameter endMargin sideMargin meshMaxEdge];

if any(~isfinite(dims)) || any(dims <= 0)
    error('All dimensions must be positive and finite.');
end

if Wap <= a_siw
    error('Aperture width must exceed the SIW width.');
end

if dvia >= lamg/5
    error('Via diameter must be smaller than lambda_g/5.');
end

dx = viaXY(:,1) - viaXY(:,1).';
dy = viaXY(:,2) - viaXY(:,2).';
Dv = hypot(dx,dy);
Dv(1:nVia+1:end) = inf;

minPitch = min(Dv(:));
wallStep = diff([backWall; sideUp],1,1);
maxPitch = max(hypot(wallStep(:,1),wallStep(:,2)));  

if maxPitch > 2*dvia + 1e-9
    error('Via leakage rule s <= 2d violated (pitch %.2f mm).',maxPitch/mm);
end

if minPitch < sqrt(2)*dvia + 0.3*mm
    error('Via posts too close: pitch %.2f mm.',minPitch/mm);
end

% Complete via cross-section inside the copper
rPost = dvia/sqrt(2);
ang   = (0:15)*2*pi/16;
xRim  = viaXY(:,1) + rPost*cos(ang);
yRim  = viaXY(:,2) + rPost*sin(ang);

if ~all(inpolygon(xRim(:),yRim(:),Vhorn(:,1),Vhorn(:,2)))
    error('A via cross-section extends outside the horn copper.');
end

% Feed clearance
feedGap = min(hypot(viaXY(:,1)-xf,viaXY(:,2))) - ...
          (dvia + feedDiameter)/sqrt(2);

if feedGap < 0.5*mm
    error('Feed probe is too close to a via.');
end

xr = xf + feedDiameter/sqrt(2)*cos(ang);
yr = feedDiameter/sqrt(2)*sin(ang);

if ~all(inpolygon(xr,yr,Vhorn(:,1),Vhorn(:,2)))
    error('Feed cross-section extends outside the copper.');
end

if nStrip > 0 && (gStrip < 0.5*mm || xLast >= BL || ya >= BW/2)
    error('Invalid aperture transition geometry.');
end

initInfo{end+1} = '--------------------------------------------';
initInfo{end+1} = 'GEOMETRY VALIDATION';
initInfo{end+1} = '--------------------------------------------';
initInfo{end+1} = sprintf('Number of Vias           : %d',nVia);
initInfo{end+1} = sprintf('Via pitch (min / max)    : %.3f / %.3f mm',minPitch/mm,maxPitch/mm);
initInfo{end+1} = sprintf('s/d and d/lambda_g       : %.2f / %.3f',maxPitch/dvia,dvia/lamg);
initInfo{end+1} = 'Geometry Validation      : PASSED';
initInfo{end+1} = '============================================';

fprintf('\n');
fprintf('%s\n',initInfo{:});

%% 6. PCB STACK CONSTRUCTION

boardShape = antenna.Rectangle( ...
    'Length',BL, ...
    'Width',BW, ...
    'Center',[BL/2 0]);

sub = dielectric( ...
    'Name','RTDuroid5880', ...
    'EpsilonR',er, ...
    'LossTangent',tand, ...
    'Thickness',h);

p = pcbStack;

p.Name           = 'SIW_Horn_EndFire';
p.BoardShape     = boardShape;
p.BoardThickness = h;
p.Layers         = {topMetal,sub,bottomMetal};

p.FeedLocations = [xf 0 1 3];
p.FeedDiameter  = feedDiameter;

p.ViaLocations = [ ...
    viaXY(:,1), ...
    viaXY(:,2), ...
    ones(nVia,1), ...
    3*ones(nVia,1)];

p.ViaDiameter  = dvia;
p.FeedViaModel = viaModel;
p.Conductor    = metal('Copper');

%% 7. ANTENNA GEOMETRY

figure('Name','SIW Horn - 3D Geometry','NumberTitle','off', ...
    'Color','w','WindowStyle','normal','Visible','on');

show(p);
title('SIW H-Plane Horn Antenna - 3D Geometry');
drawnow;

%% 8. MESH GENERATION

fprintf('\n--------------------------------------------\n');
fprintf('MESH GENERATION\n');
fprintf('--------------------------------------------\n');
fprintf('Maximum Edge Length : %.2f mm\n',meshMaxEdge/mm);
fprintf('Meshing in progress...\n');

figure('Name','SIW Horn - Mesh','NumberTitle','off', ...
    'Color','w','WindowStyle','normal','Visible','on');

tic;
mesh(p,'MaxEdgeLength',meshMaxEdge);
meshTime = toc;

title('SIW Horn Antenna - Mesh');
drawnow;

fprintf('Mesh completed in %.2f seconds.\n',meshTime);

try
    memText = strtrim(evalc('disp(memoryEstimate(p))'));
    fprintf('Estimated solver memory: %s\n',memText);
catch err
    fprintf('Memory estimate unavailable: %s\n',err.message);
end

%% 9. ELECTROMAGNETIC SIMULATION

fprintf('\n--------------------------------------------\n');
fprintf('ELECTROMAGNETIC SIMULATION\n');
fprintf('--------------------------------------------\n');
fprintf('Solving at %.2f GHz...\n',f0/1e9);

tic;
Zin = impedance(p,f0);
solveTime = toc;

Gam      = (Zin - Z0)/(Zin + Z0);
S11dB    = 20*log10(abs(Gam));
VSWR     = (1+abs(Gam))/(1-abs(Gam));
etaMis   = 1 - abs(Gam)^2;
etaMisdB = 10*log10(etaMis);

fprintf('EM solve completed in %.2f seconds.\n',solveTime);
fprintf('Input Impedance     : %.2f %+.2fj Ohm\n',real(Zin),imag(Zin));
fprintf('S11                 : %.2f dB\n',S11dB);
fprintf('Mismatch Efficiency : %.2f %%\n',100*etaMis);

%% 10. FAR-FIELD ANALYSIS

fprintf('\n--------------------------------------------\n');
fprintf('FAR-FIELD RADIATION ANALYSIS\n');
fprintf('--------------------------------------------\n');
fprintf('Computing radiation data at %.2f GHz...\n',f0/1e9);

tic;

etaRad = efficiency(p,f0);
etaRaddB = 10*log10(etaRad);

az = -180:azStep:180;
el = -90:elStep:90;
G3 = gainMatrix(p,f0,az,el);                 

[~,kc] = max(G3(:));
[ie,ia] = ind2sub(size(G3),kc);

azR = unique(min(180,max(-180,az(ia)+(-refSpan:refStep:refSpan))));
elR = unique(min(90, max(-90, el(ie)+(-refSpan:refStep:refSpan))));
Gref = gainMatrix(p,f0,azR,elR);

[Gpk,kr] = max(Gref(:));
[ie,ia] = ind2sub(size(Gref),kr);
azPk = azR(ia);
elPk = elR(ie);

Mb = gainMatrix(p,f0,[0 180],[0 1]);
Gbs   = Mb(1,1);
Gback = Mb(1,2);

if Gbs > Gpk
    Gpk = Gbs;  azPk = 0;  elPk = 0;
end

elFine = -90:cutStep:90;
azFine = -180:cutStep:180;
psi    = -180:cutStep:(180-cutStep);         

Ecut = verticalCut(p,f0,0,elFine,psi);

MH   = gainMatrix(p,f0,azFine,[0 1]);
Hcut = MH(1,1:end-1);

bwE = hpbwCircular(Ecut);
bwH = hpbwCircular(Hcut);

throughPeak = abs(azPk) > cutStep || abs(elPk) > cutStep;
bwEpk = bwE;
bwHpk = bwH;
EcutPk = [];
HcutPk = [];

if throughPeak
    EcutPk = verticalCut(p,f0,azPk,elFine,psi);
    bwEpk  = hpbwCircular(EcutPk);

    if elPk <= 89
        Mc = gainMatrix(p,f0,azFine,[elPk elPk+1]);
        HcutPk = Mc(1,1:end-1);
    else
        Mc = gainMatrix(p,f0,azFine,[elPk-1 elPk]);
        HcutPk = Mc(2,1:end-1);
    end
    bwHpk = hpbwCircular(HcutPk);       
end

D3    = G3 - etaRaddB;
Dpk   = Gpk - etaRaddB;
Dbs   = Gbs - etaRaddB;
RGpk  = Gpk + etaMisdB;
RGbs  = Gbs + etaMisdB;
etaTot = etaRad*etaMis;

dPkBs = Gpk - Gbs;
angDev = acosd(max(-1,min(1,cosd(elPk)*cosd(azPk))));
FB = Gbs - Gback;                            

psiF    = 0:cutStep:90;
iUp     = round((psiF+180)/cutStep)+1;
iDn     = round((-psiF+180)/cutStep)+1;
symErr  = max(abs(Ecut(iUp)-Ecut(iDn)));
mir     = gainMatrix(p,f0,[0 1],[-25 25]);
Gm25    = mir(1,1);
Gp25    = mir(2,1);

Glin = 10.^(G3/10);
azr = deg2rad(az);
elr = deg2rad(el);
wEl = cos(elr(:));
integ = @(M) trapz(elr,trapz(azr,M,2).*wEl);

Utot = integ(Glin);
etaInt = Utot/(4*pi);                        

wFront = double(abs(az)<90) + 0.5*double(abs(az)==90);
frontFrac = integ(Glin.*wFront)/Utot;

wUp = double(el(:)>0) + 0.5*double(el(:)==0);
upFrac = integ(Glin.*wUp)/Utot;

polDir = [0 0; 0 30; 15 0; 30 0];            
XPD = nan(size(polDir,1),1);
ARdB = nan(size(polDir,1),1);

try
    R = 100*lam0;
    aP = polDir(:,1).';
    eP = polDir(:,2).';
    pts = R*[cosd(eP).*cosd(aP); cosd(eP).*sind(aP); sind(eP)];

    [Ef,~] = EHfields(p,f0,pts);

    uV = [-sind(eP).*cosd(aP); -sind(eP).*sind(aP); cosd(eP)];
    uH = [-sind(aP); cosd(aP); zeros(size(aP))];

    Ev = sum(Ef.*uV,1).';
    Eh = sum(Ef.*uH,1).';

    XPD = 20*log10(abs(Ev)./max(abs(Eh),eps*abs(Ev)));

    S0 = abs(Ev).^2 + abs(Eh).^2;
    S2 = abs(Ev.^2 + Eh.^2);
    ARdB = 10*log10((S0+S2)./max(S0-S2,eps*S0));
catch err
    fprintf('Polarization check unavailable: %s\n',err.message);
end

patternTime = toc;
fprintf('Far-field computation completed in %.2f seconds.\n',patternTime);

%% 11. 3D RADIATION PATTERN

gFloor = Gpk - plotRange;

figure('Name','SIW Horn - 3D Radiation Pattern','NumberTitle','off', ...
    'Color','w','WindowStyle','normal','Visible','on');

[AZ,EL] = meshgrid(az,el);
rr = max(G3-gFloor,0)/plotRange;

X = rr.*cosd(EL).*cosd(AZ);
Y = rr.*cosd(EL).*sind(AZ);
Z = rr.*sind(EL);

surf(X,Y,Z,G3,'EdgeColor','none');
hold on;
plot3([0 1.3],[0 0],[0 0],'k','LineWidth',2);
text(1.35,0,0,'+x end-fire');
hold off;

axis equal;
grid on;
colormap(jet);
clim([gFloor Gpk]);
cb = colorbar;
ylabel(cb,'Gain (dBi)');
xlabel('X (boresight)');
ylabel('Y (H-plane)');
zlabel('Z (E-field direction)');
title(sprintf('3D Gain Pattern at %.1f GHz',f0/1e9));
view(40,25);
shading interp;
drawnow;

%% 12. E-PLANE POLAR RADIATION PATTERN

figure('Name','SIW Horn - E-Plane Polar Pattern','NumberTitle','off', ...
    'Color','w','WindowStyle','normal','Visible','on');

plotPolarCut(psi,Ecut,gFloor,'r', ...
    'E-Plane (x-z) Gain, dBi | 0 deg = +x, 90 deg = +z');
drawnow;

%% 13. H-PLANE POLAR RADIATION PATTERN

figure('Name','SIW Horn - H-Plane Polar Pattern','NumberTitle','off', ...
    'Color','w','WindowStyle','normal','Visible','on');

plotPolarCut(psi,Hcut,gFloor,'b', ...
    'H-Plane (x-y) Gain, dBi | 0 deg = +x, 90 deg = +y');
drawnow;

%% 14. SURFACE CURRENT DISTRIBUTION

fprintf('\n--------------------------------------------\n');
fprintf('SURFACE CURRENT DISTRIBUTION\n');
fprintf('--------------------------------------------\n');
fprintf('Plotting surface current at %.2f GHz...\n',f0/1e9);

figCurrent = figure('Name','SIW Horn - Surface Current Distribution', ...
    'NumberTitle','off','Color','w','WindowStyle','normal','Visible','on');

tic;
try
    current(p,f0);
    title(sprintf('Surface Current Distribution at %.1f GHz',f0/1e9));
    drawnow;
    currentTime = toc;
    fprintf('Current plot completed in %.2f seconds.\n',currentTime);
catch err
    currentTime = toc;
    if isgraphics(figCurrent)
        close(figCurrent);
    end
    fprintf('Surface current plot skipped: %s\n',err.message);
end

%% 15. FINAL TECHNICAL RESULTS

R = {};
R{end+1} = '============================================';
R{end+1} = '   SIW H-PLANE HORN | FINAL RESULTS';
R{end+1} = '============================================';
R{end+1} = sprintf('Frequency              : %.2f GHz',f0/1e9);
R{end+1} = sprintf('Input Impedance        : %.2f %+.2fj Ohm',real(Zin),imag(Zin));
R{end+1} = sprintf('Reflection Coefficient : %.4f %+.4fj (|G| = %.4f)', ...
    real(Gam),imag(Gam),abs(Gam));
R{end+1} = sprintf('S11 / VSWR             : %.2f dB / %.2f',S11dB,VSWR);
R{end+1} = sprintf('Mismatch Efficiency    : %.2f %%',100*etaMis);
R{end+1} = sprintf('Radiation Efficiency   : %.2f %%',100*etaRad);
R{end+1} = sprintf('Total Efficiency       : %.2f %%',100*etaTot);
R{end+1} = sprintf('Power-balance check    : %.2f %% (integrated 3D gain)',100*etaInt);
R{end+1} = sprintf('Peak Directivity       : %.2f dBi',Dpk);
R{end+1} = sprintf('Peak Gain              : %.2f dBi',Gpk);
R{end+1} = sprintf('Peak Realized Gain     : %.2f dBi',RGpk);
R{end+1} = sprintf('Boresight Directivity  : %.2f dBi',Dbs);
R{end+1} = sprintf('Boresight Gain         : %.2f dBi',Gbs);
R{end+1} = sprintf('Boresight Realized Gain: %.2f dBi',RGbs);
R{end+1} = sprintf('Peak minus Boresight   : %.2f dB',dPkBs);
R{end+1} = sprintf('Peak Direction         : Az %.0f / El %.0f deg',azPk,elPk);
R{end+1} = sprintf('Angle from +x axis     : %.1f deg',angDev);
R{end+1} = sprintf('E-Plane gain -25/+25   : %.2f / %.2f dBi',Gm25,Gp25);
R{end+1} = sprintf('E-Plane up/down error  : %.2f dB (max, forward half)',symErr);
R{end+1} = sprintf('H-Plane HPBW (el = 0)  : %s',bwText(bwH));
R{end+1} = sprintf('E-Plane HPBW (az = 0)  : %s',bwText(bwE));
if throughPeak
    R{end+1} = sprintf('Cut through peak, az   : %s (conical, el = %.0f)',bwText(bwHpk),elPk);
    R{end+1} = sprintf('Cut through peak, el   : %s (az = %.0f)',bwText(bwEpk),azPk);
end
R{end+1} = sprintf('Front-to-Back (+x/-x)  : %.2f dB',FB);
R{end+1} = sprintf('Front-hemisphere power : %.1f %%',100*frontFrac);
R{end+1} = sprintf('Upper-hemisphere power : %.1f %%',100*upFrac);
for k = 1:size(polDir,1)
    R{end+1} = sprintf('Pol. az %2.0f el %2.0f      : co/cross %s, axial ratio %s', ...
        polDir(k,1),polDir(k,2),dbText(XPD(k)),dbText(ARdB(k))); 
end
R{end+1} = sprintf('Board Dimensions       : %.1f x %.1f x %.3f mm',BL/mm,BW/mm,h/mm);
R{end+1} = sprintf('Number of Vias         : %d',nVia);

R{end+1} = '--------------------------------------------';
R{end+1} = 'TECHNICAL ASSESSMENT';
R{end+1} = '--------------------------------------------';

if dPkBs <= flatTopdB
    R{end+1} = sprintf(['Beam: end-fire. Boresight is only %.2f dB below the maximum; ' ...
        'the peak angle on this broad top is not a steering angle.'],dPkBs);
elseif dPkBs <= 3
    R{end+1} = sprintf(['Beam: +x is inside the half-power region but %.2f dB below ' ...
        'the maximum. Inspect the E and H cuts.'],dPkBs);
else
    R{end+1} = sprintf('Beam: DISPLACED. Boresight is %.2f dB below the maximum.',dPkBs);
end

R{end+1} = sprintf('Match: %.1f %% of incident power is reflected at %.2f GHz.', ...
    100*abs(Gam)^2,f0/1e9);
R{end+1} = sprintf('Back radiation: -x intensity is %.1f %% of +x intensity.', ...
    100*10^(-FB/10));

if etaRad > 1
    R{end+1} = 'WARNING: efficiency above 100 % is a numerical error. Check the mesh.';
elseif abs(etaRad-etaInt) > 0.05
    R{end+1} = ['WARNING: solver efficiency and integrated power differ by more ' ...
        'than 5 points. Check the mesh.'];
else
    R{end+1} = 'Power balance: solver efficiency agrees with the integrated pattern.';
end

R{end+1} = '--------------------------------------------';
R{end+1} = sprintf('Mesh time              : %.2f s',meshTime);
R{end+1} = sprintf('EM solution time       : %.2f s',solveTime);
R{end+1} = sprintf('Far-field time         : %.2f s',patternTime);
R{end+1} = sprintf('Surface current time   : %.2f s',currentTime);
R{end+1} = sprintf('Elapsed total so far   : %.2f s',toc(tStart));

R{end+1} = '--------------------------------------------';
R{end+1} = 'SPECIFICATION VERIFICATION';
R{end+1} = '--------------------------------------------';
R{end+1} = sprintf('%-30s: %s', ...
    sprintf('Operating Frequency = %g GHz',specFreq/1e9), ...
    specStatus(abs(f0-specFreq) < 1,isfinite(f0)));
R{end+1} = sprintf('%-30s: %s', ...
    sprintf('S11 < %g dB',specS11dB), ...
    specStatus(S11dB < specS11dB,~isnan(S11dB)));
R{end+1} = sprintf('%-30s: %s', ...
    sprintf('Peak Gain > %g dBi',specGaindBi), ...
    specStatus(Gpk > specGaindBi,isfinite(Gpk)));
R{end+1} = sprintf('%-30s: %s', ...
    sprintf('Radiation Efficiency >= %g%%',100*specEtaRad), ...
    specStatus(etaRad >= specEtaRad, ...
    isfinite(etaRad) && etaRad >= 0 && etaRad <= 1));
R{end+1} = sprintf('%-30s: %s', ...
    sprintf('Board Size <= %g x %g mm',specBL/mm,specBW/mm), ...
    specStatus(BL <= specBL+1e-9 && BW <= specBW+1e-9, ...
    isfinite(BL) && isfinite(BW)));
R{end+1} = sprintf('%-30s: %s','End-Fire Radiation', ...
    specStatus(dPkBs <= flatTopdB,isfinite(dPkBs)));
R{end+1} = sprintf('%-30s: %s','Substrate - RT/Duroid 5880', ...
    specStatus(strcmp(char(sub.Name),'RTDuroid5880') && ...
    abs(sub.EpsilonR-specEr) < 1e-9 && ...
    abs(sub.LossTangent-specTand) < 1e-9,true));
R{end+1} = '--------------------------------------------';

fprintf('\n');
fprintf('%s\n',R{:});

fid = fopen('SIW_Horn_Summary.txt','w');
if fid < 0
    warning('Could not write SIW_Horn_Summary.txt in the current folder.');
else
    fprintf(fid,'%s\n',R{:});
    fclose(fid);
end

%% 16. SAVE RESULTS

prm = struct('f0',f0,'Z0',Z0,'er',er,'tand',tand,'h',h,'a_eff',a_eff, ...
    'a_siw',a_siw,'dvia',dvia,'svia',svia,'mWall',mWall,'lb',lb,'Lg',Lg, ...
    'feedDiameter',feedDiameter,'viaModel',viaModel,'Lhorn',Lhorn, ...
    'Wap',Wap,'viaEndOffset',viaEndOffset,'nStrip',nStrip, ...
    'Lstrip',Lstrip,'gStrip',gStrip,'BL',BL,'BW',BW, ...
    'meshMaxEdge',meshMaxEdge,'fc10',fc10,'fc20',fc20,'lamg',lamg, ...
    'flareHalfAngle',thF,'phaseError',dlt);

save('SIW_Horn_Redesign_Results.mat', ...
    'prm','Vhorn','xStrip','viaXY','nVia', ...
    'Zin','Gam','S11dB','VSWR','etaMis','etaRad','etaTot','etaInt', ...
    'az','el','G3','D3','azR','elR','Gref', ...
    'psi','Ecut','Hcut','EcutPk','HcutPk', ...
    'Dpk','Gpk','RGpk','Dbs','Gbs','RGbs','dPkBs', ...
    'azPk','elPk','angDev','bwE','bwH','bwEpk','bwHpk','FB', ...
    'frontFrac','upFrac','symErr','polDir','XPD','ARdB', ...
    'meshTime','solveTime','patternTime','currentTime');

fprintf('\nResults saved: SIW_Horn_Redesign_Results.mat, SIW_Horn_Summary.txt\n');

fprintf('\nTotal execution time: %.2f seconds\n',toc(tStart));

%% 17. LOCAL HELPER FUNCTIONS

function s = makeConductor(Vhorn,xc,Ls,W)
    s = antenna.Polygon('Vertices',Vhorn);
    for k = 1:numel(xc)
        s = s + antenna.Rectangle('Length',Ls,'Width',W,'Center',[xc(k) 0]);
    end
end

function P = segmentPoints(p1,p2,smax)
    n = ceil(norm(p2-p1)/smax - 1e-9);
    t = (0:n).'/n;
    P = p1 + t.*(p2-p1);
end

function G = gainMatrix(ant,f,az,el)
    G = pattern(ant,f,az,el,'Type','gain');
    if ~isequal(size(G),[numel(el) numel(az)])
        G = G.';
    end
    if ~isequal(size(G),[numel(el) numel(az)])
        error('Unexpected pattern matrix size.');
    end
end

function g = verticalCut(ant,f,azF,elv,psi)
    azB = azF + 180;
    if azB > 180
        azB = azB - 360;
    end
    azList = sort([azF azB]);
    M = gainMatrix(ant,f,azList,elv);
    cF = find(azList == azF,1);
    cB = find(azList == azB,1);

    g = zeros(size(psi));
    for k = 1:numel(psi)
        if abs(psi(k)) <= 90
            e = psi(k);
            c = cF;
        else
            e = sign(psi(k))*180 - psi(k);
            c = cB;
        end
        [~,i] = min(abs(elv-e));
        g(k) = M(i,c);
    end
end

function bw = hpbwCircular(g)
    g = g(:);
    N = numel(g);
    step = 360/N;
    [gm,im] = max(g);
    g(~isfinite(g)) = gm - 100;
    thr = gm - 3;
    side = [NaN NaN];
    dirs = [1 -1];

    for j = 1:2
        for k = 1:N-1
            i1 = mod(im-1+dirs(j)*k,N) + 1;
            if g(i1) < thr
                i0 = mod(im-1+dirs(j)*(k-1),N) + 1;
                side(j) = (k-1 + (g(i0)-thr)/(g(i0)-g(i1)))*step;
                break;
            end
        end
    end

    bw = sum(side);
    if bw >= 360
        bw = NaN;
    end
end

function plotPolarCut(psi,g,gFloor,clr,ttl)
    th = deg2rad([psi psi(1)]);
    r  = max([g g(1)],gFloor);
    pax = polaraxes;
    polarplot(pax,th,r,clr,'LineWidth',1.8);
    pax.ThetaZeroLocation = 'right';
    pax.ThetaDir = 'counterclockwise';
    pax.RLim = [gFloor, max(g)+2];
    pax.ThetaTick = 0:30:330;
    title(pax,ttl);
end

function s = bwText(v)
    if isnan(v)
        s = 'not defined (no -3 dB crossings)';
    else
        s = sprintf('%.1f deg',v);
    end
end

function s = dbText(v)
    if isnan(v)
        s = 'n/a';
    elseif v > 60
        s = '> 60 dB';
    else
        s = sprintf('%.1f dB',v);
    end
end

function s = specStatus(isMet,isReliable)
    if ~isReliable
        s = 'NOT VERIFIED';
    elseif isMet
        s = 'MET';
    else
        s = 'NOT MET';
    end
end