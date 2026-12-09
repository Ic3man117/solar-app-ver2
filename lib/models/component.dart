 /// A solar component (panel, inverter, battery, or charge controller)
  /// used in dropdowns and system design.
  class Component {
    final String id;
    final String type;      // 'panel', 'inverter', 'battery', 'charge_controller'
    final String brand;
    final String model;
    final double? wattage;        // for panels and inverters
    final double? voltage;        // operating voltage
    final double? capacityAh;     // for batteries
    final double price;           // optional pricing for quotations
    final bool isActive;          // show/hide in dropdown

    Component({
      required this.id,
      required this.type,
      required this.brand,
      required this.model,
      this.wattage,
      this.voltage,
      this.capacityAh,
      this.price = 0,
      this.isActive = true,
    });

    /// Display text for dropdowns, e.g. "Generic 350W Monocrystalline"
    String get dropdownLabel {
      String spec;
      if (type == 'panel' || type == 'inverter') {
        spec = '${wattage?.toStringAsFixed(0)}W';
      } else if (type == 'battery') {
        spec = '${voltage?.toStringAsFixed(0)}V ${capacityAh?.toStringAsFixed(0)}Ah';
      } else {
        spec = '${wattage?.toStringAsFixed(0)}A';
      }
      return '$brand $model • $spec';
    }

    /// Short summary for the design results
    String get summary {
      return '$brand $model';
    }

    /// Create a copy with updated fields (for editing components)
    Component copyWith({
      String? id,
      String? type,
      String? brand,
      String? model,
      double? wattage,
      double? voltage,
      double? capacityAh,
      double? price,
      bool? isActive,
    }) {
      return Component(
        id: id ?? this.id,
        type: type ?? this.type,
        brand: brand ?? this.brand,
        model: model ?? this.model,
        wattage: wattage ?? this.wattage,
        voltage: voltage ?? this.voltage,
        capacityAh: capacityAh ?? this.capacityAh,
        price: price ?? this.price,
        isActive: isActive ?? this.isActive,
      );
    }
  }
