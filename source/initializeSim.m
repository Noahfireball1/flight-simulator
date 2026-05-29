function [model,dir] = initializeSim(inputFilePath,dir)

% Initializes simulation variables, structures, etc...
printText(1)
config = ReadYaml(inputFilePath);
general = config.general;
aircraft = config.aircraft;
[~,configName,~] = fileparts(inputFilePath);

%% General
date = datetime(general.year,general.month,general.day);

if ~isempty(general.outputDir)
    dir.output = general.outputDir;
end

%% Model Related Properties

% Loading in required tables
printText(3)
load(append(dir.tables,"DA40.mat"));
printText(4)
load(append(dir.tables,"DA40ENGINE.mat"));
printText(5)
load(append(dir.tables,"DA40PF.mat"));
printText(6)
load(append(dir.tables,"DA40ST.mat"));
load(append(dir.tables,"DA40STGEOM.mat"));
load("DA40PROP.mat");
selWaypoints = load(sprintf('%s.mat',aircraft.waypoints));

% Reading in Flight Vehicle's Initial State
u = aircraft.initialState.u;
v = aircraft.initialState.v;
w = aircraft.initialState.w;
p = aircraft.initialState.p;
q = aircraft.initialState.q;
r = aircraft.initialState.r;
lat = aircraft.initialState.lat;
long = aircraft.initialState.long;
alt = aircraft.initialState.alt;
phi = str2num(aircraft.initialState.phi);
theta = str2num(aircraft.initialState.theta);
psi = str2num(aircraft.initialState.psi);

printText(10)
fprintf('\t\t\t')
model = Simulink.SimulationInput('DA40_Flight_Model');
model = model.setVariable('Start_Time',0);
model = model.setVariable('End_Time',general.duration);
model = model.setVariable('Time_Step',1/aircraft.frequency);
model = model.setVariable('Initial_X',[u;v;w;p;q;r;lat;long;alt;phi;theta;psi]);
model = model.setVariable('dayofyear',day(date,"dayofyear"));
model = model.setVariable('STGeometry',ST_Geometry);
model = model.setVariable('Vehicle',Vehicle);
model = model.setVariable('MOI',Vehicle.MassProp.MOI);
model = model.setVariable('StNumbers',STNumbers);
model = model.setVariable('BSFC_LUT',BSFC_LUT);
model = model.setVariable('PowerFactor_LUT',PowerFactor_LUT);
end

