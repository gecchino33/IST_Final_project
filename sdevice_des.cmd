File
{
	* INPUT FILES
	Grid      = "n1_presimulation_fps.tdr"
	* physical parameters
	* Parameter = "sdevice.par"

	* OUTPUT FILES
	Plot    = "n@node@_des.tdr"
	* electrical characteristics at the electrodes
	Current = "n@node@_des.plt"
}

Electrode
{
	{ name="source"    Voltage=0.0 }
	{ name="drain"     Voltage=0.0 }
	{ name="gate"      Voltage=0.0 }
	{ name="substrate" Voltage=0.0 }
}

Thermode
{
	{ Name = "source"    Temperature = 300 }
	{ Name = "drain"     Temperature = 300 }
	{ Name = "gate"      Temperature = 300 }
	{ Name = "substrate" Temperature = 300 }
}

Physics
{
	EffectiveIntrinsicDensity(NoBandGapNarrowing)
	Mobility(DopingDependence Enormal HighFieldSaturation)
	Recombination(SRH)
	Temperature=300
}

Physics (Material = "Tungsten")
{
    MetalWorkfunction(Workfunction = 4.75)
}

Plot
{
	Potential ElectricField/Vector
	eEparallel eEnormal
	hEparallel hEnormal
	eDensity hDensity SpaceCharge
	Affinity IntrinsicDensity
	eCurrent/Vector hCurrent/Vector TotalCurrentDensity/Vector
	eMobility hMobility eVelocity hVelocity
	Doping DonorConcentration AcceptorConcentration
	DonorPlusConcentration AccepMinusConcentration
	ConductionBandEnergy ValenceBandEnergy
	eQuasiFermiEnergy hQuasiFermiEnergy
	eAvalancheGeneration hAvalancheGeneration
	BandGap DielectricConstant
}

Math
{
	Extrapolate
	* use full derivatives in Newton method
	Derivatives
	* control on relative errors
	RelErrControl
	* relative error = 10^(-Digits)
	Digits=5
	* maximum number of iterations at each step
	Iterations=100
	ExitOnFailure
}

Solve
{
	# 1. Soluzione iniziale all'equilibrio (tutti i terminali a 0 V)
	Poisson
	Coupled { Poisson Electron Hole }
	Plot(FilePrefix="equil")
	Save(FilePrefix="equil")

	# 2. Transcaratteristica ID-VG lineare (VDS = -0.05 V)
	quasistationary (InitialStep=0.05 MaxStep=0.2 MinStep=1e-4
		Goal { name="drain" voltage=-0.05 })
	{ coupled { Poisson Electron Hole } }

	NewCurrentPrefix = "IDVG_VD0d05_"
	quasistationary (InitialStep=0.01 MaxStep=0.05 MinStep=1e-5
		Goal { name="gate" voltage=-1.0 })
	{
		coupled { Poisson Electron Hole }
		CurrentPlot ( Time = (range = (0 1) intervals = 100) )
		Plot(FilePrefix = "IDVG_lin" Time=(1.0))
	}

	# 3. Transcaratteristica ID-VG in saturazione (VDS = -1.0 V)
	NewCurrentPrefix = "IDVG_VD1d0_"
	Load(FilePrefix="equil")

	quasistationary (InitialStep=0.02 MaxStep=0.1 MinStep=1e-4
		Goal { name="drain" voltage=-1.0 })
	{ coupled { Poisson Electron Hole } }

	
	quasistationary (InitialStep=0.01 MaxStep=0.05 MinStep=1e-5
		Goal { name="gate" voltage=-1.0 })
	{
		coupled { Poisson Electron Hole }
		CurrentPlot ( Time = (range = (0 1) intervals = 100) )
		Plot(FilePrefix = "IDVG_sat" Time=(1.0))
	}

	# 4. Caratteristica di uscita ID-VD con canale acceso (VGS = -1.0 V)
	NewCurrentPrefix = "IDVD_VG1d0_"
	Load(FilePrefix="equil")

	quasistationary (InitialStep=0.02 MaxStep=0.1 MinStep=1e-4
		Goal { name="gate" voltage=-1.0 })
	{ coupled { Poisson Electron Hole } }

	
	quasistationary (InitialStep=0.01 MaxStep=0.05 MinStep=1e-5
		Goal { name="drain" voltage=-1.0 })
	{
		coupled { Poisson Electron Hole }
		CurrentPlot ( Time = (range = (0 1) intervals = 100) )
		Plot(FilePrefix = "IDVD_on" Time=(1.0))
	}
}
