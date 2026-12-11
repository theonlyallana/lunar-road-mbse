package LRD_Variants {
    doc /*
     * Variability: the road presets and awake-load presets the viewer can choose.
     * All road values are assumed placeholders until test data or a source exists.
     * Trip times assume a straight 1.5 km route with no detours or waiting.
     * Road types (change request #8) sit beside the spec's benefit presets: their construction
     * methods are sourced, but how a rover drives on them is assumed.
     * The stored run set is 3 no-road plus 18 road runs per scenario, 42 in total.
     */

    private import ScalarValues::*;
    private import ISQ::*;
    private import SI::*;
    public import LRD_Structure::*;

    part def RoadPreset {
        attribute speedMadeGoodFlat : SpeedValue;
        attribute slipMultiplier : Real;
        attribute rollingResistance : Real;
        attribute maxWaypointSpacing : LengthValue;
        attribute tripTimeStraight1500m : DurationValue;
    }

    // No-road speed made good and waypoint spacing are sourced ('='). Every other
    // road value is an assumed placeholder ('default'), and trip times are derived
    // from the assumed speeds.

    part noRoad : RoadPreset {
        attribute :>> speedMadeGoodFlat = 0.8 [cm/s];
        attribute :>> slipMultiplier default 1.0;
        attribute :>> rollingResistance default 0.2;
        attribute :>> maxWaypointSpacing = 8 [m];
        attribute :>> tripTimeStraight1500m default 52 [h];   // derived
    }

    part halfBenefit : RoadPreset {
        attribute :>> speedMadeGoodFlat default 1.2 [cm/s];
        attribute :>> slipMultiplier default 0.75;
        attribute :>> rollingResistance default 0.15;
        attribute :>> maxWaypointSpacing default 8 [m];
        attribute :>> tripTimeStraight1500m default 35 [h];   // derived
    }

    part expectedBenefit : RoadPreset {
        attribute :>> speedMadeGoodFlat default 1.6 [cm/s];
        attribute :>> slipMultiplier default 0.5;
        attribute :>> rollingResistance default 0.1;
        attribute :>> maxWaypointSpacing default 8 [m];
        attribute :>> tripTimeStraight1500m default 26 [h];   // derived
    }

    part highBenefit : RoadPreset {
        attribute :>> speedMadeGoodFlat default 3.2 [cm/s];
        attribute :>> slipMultiplier default 0.25;
        attribute :>> rollingResistance default 0.05;
        attribute :>> maxWaypointSpacing default 16 [m];
        attribute :>> tripTimeStraight1500m default 13 [h];   // derived
    }

    // Road types: construction sourced, mobility values assumed (lunar-road-sim base.yaml)

    part compactedRegolith : RoadPreset {
        doc /* Regolith graded and compacted in place; loose dust remains on the surface. */
        attribute :>> speedMadeGoodFlat default 1.6 [cm/s];
        attribute :>> slipMultiplier default 0.6;
        attribute :>> rollingResistance default 0.12;
        attribute :>> maxWaypointSpacing default 8 [m];
        attribute :>> tripTimeStraight1500m default 26 [h];   // derived
    }

    part stabilisedRegolith : RoadPreset {
        doc /* Regolith mixed with a binder and laid by a paver (Michigan Tech and SpaceFactory tests). */
        attribute :>> speedMadeGoodFlat default 2.4 [cm/s];
        attribute :>> slipMultiplier default 0.4;
        attribute :>> rollingResistance default 0.08;
        attribute :>> maxWaypointSpacing default 12 [m];
        attribute :>> tripTimeStraight1500m default 17 [h];   // derived
    }

    part laserMeltedPavers : RoadPreset {
        doc /* Regolith melted into interlocking glassy tiles (ESA PAVER study). */
        attribute :>> speedMadeGoodFlat default 4.0 [cm/s];
        attribute :>> slipMultiplier default 0.2;
        attribute :>> rollingResistance default 0.04;
        attribute :>> maxWaypointSpacing default 16 [m];
        attribute :>> tripTimeStraight1500m default 10 [h];   // derived
    }

    variation part def RoadPresetChoices :> RoadPreset {
        variant noRoad;
        variant halfBenefit;
        variant expectedBenefit;
        variant highBenefit;
        variant compactedRegolith;
        variant stabilisedRegolith;
        variant laserMeltedPavers;
    }

    variation attribute def AwakeLoadChoices :> PowerValue {
        variant attribute lowLoad = 150 [W];
        variant attribute nominalLoad = 250 [W];
        variant attribute highLoad = 350 [W];
    }

    enum def ScenarioKind {
        doc /* R1 baseline with no moving shadow on the main route; R2 with a real moving shadow. */
        R1_Baseline;
        R2_MovingShadow;
    }

    // The family of runs the viewer can select from
    abstract part demoRunFamily : LunarRoadDemoSystem {
        part roadPreset : RoadPresetChoices[1];
        attribute awakeLoadPreset : AwakeLoadChoices[1];
        attribute scenarioKind : ScenarioKind;
    }

    // Two example configurations from the run set
    part r1NoRoadNominal :> demoRunFamily {
        part redefines roadPreset = roadPreset::noRoad;
        attribute redefines awakeLoadPreset = awakeLoadPreset::nominalLoad;
        attribute redefines scenarioKind = ScenarioKind::R1_Baseline;
    }

    part r2ExpectedRoadNominal :> demoRunFamily {
        part redefines roadPreset = roadPreset::expectedBenefit;
        attribute redefines awakeLoadPreset = awakeLoadPreset::nominalLoad;
        attribute redefines scenarioKind = ScenarioKind::R2_MovingShadow;
    }
}
