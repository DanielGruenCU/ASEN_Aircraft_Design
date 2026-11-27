%ASEN MAIN_AIRCRAFT_DESIGN_CODE.m
%Authors: John Mah, Maggie Wussow, Jonathan Morris
%Last Update:  Spring 26
%Main script intended to serve as a baseline for comparisson for a variety
%of aircraft. Currently includes Cessna 172, F-16, Boeing 747-200 and T38. Each
%aircraft's section is meant to be ran individually (cmd/ctrl+enter or click 'run as
%section'). Also includes an OpenVSP verification case for a Cessna 172 and
%a T38 (using the same mission profile and point performance requirements
%as an F16).
%Sections for user input are denoted by %%%%%%%%%%%
%Required subfunctions:
%
%Main Model Functions:
%aero_analysis.m
%sizing.m
%sizing_VSP.m
%point_performance.m
%
%All MSN_SEG Functions
%MSN_SEG_Handler.m
%
%All Constraint_EQ Functions
%Point_Performance_handler.m
%
%Additional Helper functions found in: 
%Main Model Functions/Helper Functions for Aero and Mission Sizing
%
% %% Simple Geometry & First-Order Aero Analysis Excel Spreadsheet Version
% %Initialize Workspace
% clear
% clc
% close all
% 
% %Add folder and subfolder paths
% addpath(genpath('Display Functions'));
% addpath(genpath('Input Excel Sheets'));
% addpath(genpath('Main Model Functions'));
% addpath(genpath('Read Input Functions'));
% addpath(genpath('Validation Test Files'));

% %% PHASE 1 - FIRST ORDER INITIAL CONCEPT
% %%%%%%%%%%%%%%%%USER INPUTS%%%%%%%%%%%%%%%%%%%
% codeversion = "excel";
% activeFile = matlab.desktop.editor.getActiveFilename;
% [scriptFolder, ~, ~] = fileparts(activeFile);
% outputfolder = fullfile(scriptFolder, "Output Excel Sheets");
% if ~exist(outputfolder, 'dir')
%     mkdir(outputfolder);
% end
% 
% %Aero Analysis
% Configuration_filename="ASEN4138_TestCases_Fine.xlsx";
% 
% %Sizing Analysis
% W_crew = 450; %lb
% W_pay_fixed = 10000; %lb
% W_pay_drop = 0; %lb
% W0_guess=16000;
% config_row=5; %Geometric definition row number not including header (in design configuration spreadsheet file)
% MissionProfile_filename="Mission_Profile_Template.xlsx";
% sheetnumber=7; %Mission profile sheet number (Mission_Profile_Template.xlsx)
% ProfileName="Proto";
% writeFlag=true;
% displayFlag=true;% flag for displaying additional iteration and segment data
% 
% %Point Performance
% Requirements_filename="Requirements_Input_Template.xlsx";
% sheetnumber_req=6;
% RequirementName="FlyingSub";
% W_S_range = linspace(40,120,100);
% 
% %%%%%%%%%%%%%%%%%%%END INPUTS%%%%%%%%%%%%%%%%%%
% 
% msgs = []; %passthrough variable which collects warnings and other information for output
% msgs.warnings = [];
% %%Aero Analysis
% [Design_Input,Propulsion_Input,DragPolar_Model,WaveDrag_Data,msgs]=aero_analysis(Configuration_filename,msgs);
% disp(DragPolar_Model(config_row,:))
% 
% %%Mission Performance/Sizing Analysis
% MSN_Profile=Read_MSN_Profile(MissionProfile_filename,sheetnumber,ProfileName);
% [W0,FinalWeightData,IterationData,FinalSegmentData,outputTable,msgs]=sizing(MSN_Profile,config_row,W0_guess,Design_Input,Propulsion_Input,DragPolar_Model,WaveDrag_Data,W_crew,W_pay_fixed,W_pay_drop,msgs);
% [RangeFactor_Data,M_eval_range,Alt_eval_range,RF_W] = RangeFactor(config_row,FinalWeightData,Design_Input,Propulsion_Input,DragPolar_Model,WaveDrag_Data);
% displaySizingData(displayFlag,W0,FinalSegmentData,FinalWeightData,IterationData,outputTable,MSN_Profile);
% outputfilename = writeSizingData(writeFlag,W0,FinalSegmentData,FinalWeightData,IterationData,outputTable,DragPolar_Model,ProfileName,codeversion,outputfolder);
% 
% %%Point Performance Analysis
% Req_Input=Read_Requirements_Input(Requirements_filename,sheetnumber_req,RequirementName);
% msgs = point_performance(Design_Input,config_row,W0,Propulsion_Input,DragPolar_Model,WaveDrag_Data,outputTable,Req_Input,W_S_range,msgs);
% 
% writemsgs(msgs,outputfilename) %output warnings to output file

%% PHASE 2 AND 3 - HIGHER ORDER OPENVSP ANALYSIS
% OpenVSP Geometry & Aero Analysis Version 
%Initialize Workspace
clear
clc
close all

% Add folder and subfolder paths
addpath(genpath('Display Functions'));
addpath(genpath('Input Excel Sheets'));
addpath(genpath('Main Model Functions'));
addpath(genpath('Read Input Functions'));
addpath(genpath('Validation Test Files'));

%%%%%%%%%%%%%%%%USER INPUTS%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

codeversion = "VSP";
activeFile = matlab.desktop.editor.getActiveFilename;
[scriptFolder, ~, ~] = fileparts(activeFile);
outputfolder = fullfile(scriptFolder, "Output Excel Sheets");
if ~exist(outputfolder, 'dir')
    mkdir(outputfolder);
end

displayFlag=true;
writeFlag=true;
W_crew = 450; %lb
W_pay_fixed = 1600; %lb 1600
W_pay_drop = 0; %lb
W0_guess=10000; % 10000
MissionProfile_filename="Mission_Profile_Template.xlsx";
sheetnumber=7; %Mission profile sheet number (Mission_Profile_Template.xlsx)
ProfileName="Proto";
% These inputs allow for varaibles to be input as matrixes which can be switched based
% on the i or iteration number. If only single values leave i as 1.
%%% From Design Input Tab or OpenVSP Geometry

% General
Config=1;
Design_Input.ACType = {'Flying_Boat_Prop','Flying_Boat_Prop'};
%The options are Jet_Fighter, Jet_Trainer, Jet_Transport, Miliarty_Cargo/Bomber, GA_Single, GA_Twin, Ag_Aircraft, Turboprop_Twin, Flying_Boat, Homebuilt_Metal/wood, Homebuilt_Composite
Design_Input.M_max = [.23,.23]; % .23
% Wing
Design_Input.AR_w = [5.37,5.37];
Design_Input.Sref_w = [300,300];
Design_Input.Sweep_w = [4.6,4.6];
% Airfoil
Design_Input.AirfoilThick_w = [0.12,0.12];
% Propulsion
%Type of propulsion used in design
Propulsion_Input.PropType = {'PROP_Electric','PROP_Electric'};
%The options are PROP_Fuel, PROP_Electric,
%JET_HBP_Turbofan,JET_LBP_Turbofan, PROP_Turboprop, PROP_Turbocharged
Propulsion_Input.Number = [2,2]; %Number of engines
Propulsion_Input.TA_mil_sl = [0,0]; %Per engine static,uninstalled thrust @ s.l.
Propulsion_Input.TSFC_mil_sl = [0,0]; %TSFC in mil power (lb/hr/lb)
Propulsion_Input.TA_AB_sl = [0,0]; %Per engine static,uninstalled thrust, w/AB @ s.l.
Propulsion_Input.TSFC_AB_sl = [0,0]; %TSFC in AB power (lb/hr/lb)
Propulsion_Input.Install_loss = [.1,.1]; %Installation loss (% in decimal value)
Propulsion_Input.PA_shp_sl = [520,520]; %Shaft horsepower for prop engine, uninstalled @ s.l.
Propulsion_Input.SFC_sl = [0,0]; %SFC (lb/hr/hp)
Propulsion_Input.Prop_eff = [0.8,0.8]; %Propellor efficiency
Propulsion_Input.Prop_Dia = [0,0]; %prop diameter in feet, right now only used for turboprop model!
Propulsion_Input.Esb_Real = [364.5,364.5];
Propulsion_Input.eta_b2s = [0.9,0.9];

%%% OpenVSP file names
% all the file names that need to be read in (if subsonic all but the first
% 2 can be left empty)
file_location = "OpenVSP_Files copy/FlyingSubProtoVSPaeroFiles/"; %if you have a seperate folder where you store all the output OpenVSP files please put them here. If not leave it as ""
sub_parasite_file_name = {"ParasiteDrag2.0.0.csv","ParasiteDrag2.0.0.csv"};
sub_aero_file_name = {"FlyingSubProtoThin&Thick2.0.0.polar.xlsx","FlyingSubProtoThin&Thick2.0.0.polar.xlsx"};

peakWave_wave_file_name = {"",""};
peakWave_parasite_file_name = {"",""};
maxDesign_wave_file_name = {"",""};
maxDesign_parasite_file_name = {"",""};

%Point Performance
Requirements_filename="Requirements_Input_Template.xlsx";
sheetnumber_req=6;
RequirementName="FlyingSub";
W_S_range = linspace(20,120,100);

%%%%%%%%%%%%%%%%%%%END INPUTS%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

msgs = []; %passthrough variable which collects warnings and other information for output
msgs.warnings = [];
%%Mission Performance/Sizing Analysis
MSN_Profile=Read_MSN_Profile(MissionProfile_filename,sheetnumber,ProfileName);
[W0,FinalWeightData,IterationData,FinalSegmentData,outputTable,DragPolar_Model,WaveDrag_Data,msgs]=sizing_VSP(MSN_Profile,Config,W0_guess,Design_Input,Propulsion_Input,W_crew,W_pay_fixed,W_pay_drop,file_location,sub_parasite_file_name,sub_aero_file_name,peakWave_wave_file_name,peakWave_parasite_file_name,maxDesign_wave_file_name,maxDesign_parasite_file_name,msgs);
% [RangeFactor_Data,M_eval_range,Alt_eval_range,RF_W] = RangeFactor(Config,FinalWeightData,Design_Input,Propulsion_Input,DragPolar_Model,WaveDrag_Data);
displaySizingData(displayFlag,W0,FinalSegmentData,FinalWeightData,IterationData,outputTable,MSN_Profile);
outputfilename = writeSizingData(writeFlag,W0,FinalSegmentData,FinalWeightData,IterationData,outputTable,DragPolar_Model,ProfileName,codeversion,outputfolder);

%%Point Performance Analysis
Req_Input=Read_Requirements_Input(Requirements_filename,sheetnumber_req,RequirementName);
msgs = point_performance(Design_Input,Config,W0,Propulsion_Input,DragPolar_Model,WaveDrag_Data,outputTable,Req_Input,W_S_range,msgs);

writemsgs(msgs,outputfilename) %output warnings to output file
