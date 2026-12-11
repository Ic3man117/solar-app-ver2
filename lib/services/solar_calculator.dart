  import '../models/gadget.dart';
  import '../models/component.dart';

  /// Result of the solar system sizing calculation.
  class SolarSystemDesign {
    final double totalDailyWh;
    final double totalAppliancePowerW;
    final int systemVoltage;
    final double batteryAh;
    final int batteryQuantity;
    final double totalPanelWattage;
    final int panelQuantity;
    final double inverterSizeW;
    final double chargeControllerAmps;
    final double wireSizeMm2;

    SolarSystemDesign({
      required this.totalDailyWh,
      required this.totalAppliancePowerW,
      required this.systemVoltage,
      required this.batteryAh,
      required this.batteryQuantity,
      required this.totalPanelWattage,
      required this.panelQuantity,
      required this.inverterSizeW,
      required this.chargeControllerAmps,
      required this.wireSizeMm2,
    });
  }

  /// Solar sizing calculator using international off-grid guidelines.
  class SolarCalculator {
    static const double sunHoursPerDay = 5.0;
    static const int daysAutonomy = 2;
    static const double depthOfDischarge = 0.5;
    static const double systemLosses = 0.85;
    static const double inverterEfficiency = 0.90;

    static SolarSystemDesign calculate(List<Gadget> gadgets) {
      if (gadgets.isEmpty) {
        return _emptyDesign();
      }

      // 1. Total daily energy consumption (Wh) and total appliance power (W)
      double totalDailyWh = 0;
      double totalAppliancePowerW = 0;

      for (final g in gadgets) {
        totalDailyWh += g.dailyWh;
        totalAppliancePowerW += g.power;
      }

      // 2. System voltage based on load size
      int systemVoltage;
      if (totalAppliancePowerW <= 1000) {
        systemVoltage = 12;
      } else if (totalAppliancePowerW <= 3000) {
        systemVoltage = 24;
      } else {
        systemVoltage = 48;
      }

      // 3. Battery sizing
      double batteryEnergyWh = totalDailyWh / inverterEfficiency;
      double requiredBankWh = (batteryEnergyWh * daysAutonomy) / depthOfDischarge;
      double requiredBankAh = requiredBankWh / systemVoltage;

      const double referenceBatteryAh = 200;
      int batteryQuantity = (requiredBankAh / referenceBatteryAh).ceil();
      if (batteryQuantity < 1) batteryQuantity = 1;
      double actualBatteryAh = batteryQuantity * referenceBatteryAh;

      // 4. Solar panel sizing
      double energyToReplaceWh = batteryEnergyWh / systemLosses;
      double requiredPanelWattage = energyToReplaceWh / sunHoursPerDay;

      const double referencePanelW = 350;
      int panelQuantity = (requiredPanelWattage / referencePanelW).ceil();
      if (panelQuantity < 1) panelQuantity = 1;
      double actualPanelWattage = panelQuantity * referencePanelW;

      // 5. Inverter sizing (load + 25% margin, rounded to standard sizes)
      double inverterSizeW = totalAppliancePowerW * 1.25;
      inverterSizeW = _roundUpInverter(inverterSizeW);

      // 6. Charge controller sizing
      double chargeControllerAmps = (actualPanelWattage / systemVoltage) * 1.25;

      // 7. Wire size estimate
      double maxCurrent = actualPanelWattage / systemVoltage;
      double wireSizeMm2 = _estimateWireSize(maxCurrent);

      return SolarSystemDesign(
        totalDailyWh: totalDailyWh,
        totalAppliancePowerW: totalAppliancePowerW,
        systemVoltage: systemVoltage,
        batteryAh: actualBatteryAh,
        batteryQuantity: batteryQuantity,
        totalPanelWattage: actualPanelWattage,
        panelQuantity: panelQuantity,
        inverterSizeW: inverterSizeW,
        chargeControllerAmps: chargeControllerAmps,
        wireSizeMm2: wireSizeMm2,
      );
    }

    static SolarSystemDesign _emptyDesign() {
      return SolarSystemDesign(
        totalDailyWh: 0,
        totalAppliancePowerW: 0,
        systemVoltage: 12,
        batteryAh: 0,
        batteryQuantity: 0,
        totalPanelWattage: 0,
        panelQuantity: 0,
        inverterSizeW: 0,
        chargeControllerAmps: 0,
        wireSizeMm2: 0,
      );
    }

    static double _roundUpInverter(double requiredW) {
      final standardSizes = [300, 500, 1000, 1500, 2000, 3000, 4000, 5000, 8000, 10000];
      for (final size in standardSizes) {
        if (size >= requiredW) return size.toDouble();
      }
      return 10000.0;
    }

    static double _estimateWireSize(double maxCurrentAmps) {
      if (maxCurrentAmps <= 10) return 2.5;
      if (maxCurrentAmps <= 20) return 4;
      if (maxCurrentAmps <= 30) return 6;
      if (maxCurrentAmps <= 40) return 10;
      if (maxCurrentAmps <= 60) return 16;
      if (maxCurrentAmps <= 80) return 25;
      return 35;
    }
  }
