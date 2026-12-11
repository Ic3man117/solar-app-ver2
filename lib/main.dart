 import 'package:flutter/material.dart';
  import 'package:intl/intl.dart';
  import 'models/gadget.dart';
  import 'models/component.dart';
  import 'models/database_helper.dart';
  import 'services/solar_calculator.dart';

  void main() {
    runApp(const SolarApp());
  }

  class SolarApp extends StatelessWidget {
    const SolarApp({super.key});

    @override
    Widget build(BuildContext context) {
      return MaterialApp(
        title: 'Solar Quotation',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.orange,
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      );
    }
  }

  // ============================================================
  // HOME SCREEN - Tab navigation
  // ============================================================
  class HomeScreen extends StatefulWidget {
    const HomeScreen({super.key});

    @override
    State<HomeScreen> createState() => _HomeScreenState();
  }

  class _HomeScreenState extends State<HomeScreen> {
    int _selectedIndex = 0;

    final List<Widget> _screens = const [
      GadgetsScreen(),
      DesignScreen(),
      ComponentsScreen(),
    ];

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Solar Quotation'),
        ),
        body: _screens[_selectedIndex],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (i) => setState(() => _selectedIndex = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.lightbulb),
              label: 'Gadgets',
            ),
            NavigationDestination(
              icon: Icon(Icons.solar_power),
              label: 'Design',
            ),
            NavigationDestination(
              icon: Icon(Icons.list),
              label: 'Components',
            ),
          ],
        ),
      );
    }
  }

  // ============================================================
  // GADGETS SCREEN - Add/view appliances
  // ============================================================
  class GadgetsScreen extends StatefulWidget {
    const GadgetsScreen({super.key});

    @override
    State<GadgetsScreen> createState() => _GadgetsScreenState();
  }

  class _GadgetsScreenState extends State<GadgetsScreen> {
    final db = DatabaseHelper();
    final _nameCtrl = TextEditingController();
    final _voltageCtrl = TextEditingController();
    final _currentCtrl = TextEditingController();
    final _powerCtrl = TextEditingController();
    final _hoursCtrl = TextEditingController();
    List<Gadget> _gadgets = [];
    bool _isLoading = true;

    @override
    void initState() {
      super.initState();
      _loadGadgets();
    }

    Future<void> _loadGadgets() async {
      final list = await db.getGadgets();
      setState(() {
        _gadgets = list;
        _isLoading = false;
      });
    }

    Future<void> _saveGadget() async {
      final name = _nameCtrl.text.trim();
      final voltage = double.tryParse(_voltageCtrl.text) ?? 0;
      final current = double.tryParse(_currentCtrl.text) ?? 0;
      final power = double.tryParse(_powerCtrl.text) ?? 0;
      final hours = double.tryParse(_hoursCtrl.text) ?? 0;

      if (name.isEmpty || power <= 0 || hours <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill all fields correctly')),
        );
        return;
      }

      final g = Gadget(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        voltage: voltage,
        current: current,
        power: power,
        hoursPerDay: hours,
        createdAt: DateTime.now(),
      );

      await db.insertGadget(g);
      _nameCtrl.clear();
      _voltageCtrl.clear();
      _currentCtrl.clear();
      _powerCtrl.clear();
      _hoursCtrl.clear();
      await _loadGadgets();
    }

    Future<void> _deleteGadget(String id) async {
      await db.deleteGadget(id);
      await _loadGadgets();
    }

    @override
    Widget build(BuildContext context) {
      if (_isLoading) {
        return const Center(child: CircularProgressIndicator());
      }

      return Column(
        children: [
          // Add gadget form
          Padding(
            padding: const EdgeInsets.all(12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      'Add Gadget',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Gadget name (e.g. LED TV)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _voltageCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Voltage (V)',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _currentCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Current (A)',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _powerCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Power (W)',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _hoursCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Hours/day',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _saveGadget,
                        child: const Text('Add Gadget'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Gadget list
          Expanded(
            child: _gadgets.isEmpty
                ? const Center(child: Text('No gadgets added yet'))
                : ListView.builder(
                    itemCount: _gadgets.length,
                    itemBuilder: (context, index) {
                      final g = _gadgets[index];
                      return Dismissible(
                        key: Key(g.id),
                        onDismissed: (_) => _deleteGadget(g.id),
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        child: ListTile(
                          title: Text(g.name),
                          subtitle: Text(
                            '${g.power.toStringAsFixed(0)}W • '
                            '${g.hoursPerDay.toStringAsFixed(1)}h/day • '
                            '${g.dailyWh.toStringAsFixed(0)} Wh/day',
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteGadget(g.id),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      );
    }

    @override
    void dispose() {
      _nameCtrl.dispose();
      _voltageCtrl.dispose();
      _currentCtrl.dispose();
      _powerCtrl.dispose();
      _hoursCtrl.dispose();
      db.close();
      super.dispose();
    }
  }

  // ============================================================
  // DESIGN SCREEN - Solar system sizing + quotation
  // ============================================================
  class DesignScreen extends StatefulWidget {
    const DesignScreen({super.key});

    @override
    State<DesignScreen> createState() => _DesignScreenState();
  }

  class _DesignScreenState extends State<DesignScreen> {
    final db = DatabaseHelper();
    List<Gadget> _gadgets = [];
    SolarSystemDesign? _design;
    bool _isLoading = true;

    // Component selection (dropdowns)
    Component? _selectedPanel;
    Component? _selectedInverter;
    List<Component> _panels = [];
    List<Component> _inverters = [];

    // Override values (user can adjust within guidelines)
    int? _overridePanelQty;
    int? _overrideBatteryQty;

    @override
    void initState() {
      super.initState();
      _loadData();
    }

    Future<void> _loadData() async {
      final gadgets = await db.getGadgets();
      final panels = await db.getComponentsByType('panel');
      final inverters = await db.getComponentsByType('inverter');

      setState(() {
        _gadgets = gadgets;
        _panels = panels;
        _inverters = inverters;
        _isLoading = false;
      });

      if (gadgets.isNotEmpty) {
        _calculate();
      }
    }

    void _calculate() {
      setState(() {
        _design = SolarCalculator.calculate(_gadgets);

        // Auto-select panel closest to recommended wattage
        if (_panels.isNotEmpty) {
          _selectedPanel = _panels.first;
          _overridePanelQty = _design!.panelQuantity;
        }

        // Auto-select inverter closest to recommended size
        if (_inverters.isNotEmpty) {
          _inverters.sort((a, b) {
            final da = ((a.wattage ?? 0) - _design!.inverterSizeW).abs();
            final db_ = ((b.wattage ?? 0) - _design!.inverterSizeW).abs();
            return da.compareTo(db_);
          });
          _selectedInverter = _inverters.first;
        }

        _overrideBatteryQty = _design!.batteryQuantity;
      });
    }

    void _recalculateWithOverrides() {
      if (_design == null) return;

      // User overrides: panel qty and battery qty
      final panelQty = _overridePanelQty ?? _design!.panelQuantity;
      final batteryQty = _overrideBatteryQty ?? _design!.batteryQuantity;

      // Recalculate derived values based on overrides
      final panelWattage = (_selectedPanel?.wattage ?? 350) * panelQty;
      final batteryAh = (_selectedBattery?.capacityAh ?? 200) * batteryQty;

      setState(() {
        _design = SolarSystemDesign(
          totalDailyWh: _design!.totalDailyWh,
          totalAppliancePowerW: _design!.totalAppliancePowerW,
          systemVoltage: _design!.systemVoltage,
          batteryAh: batteryAh,
          batteryQuantity: batteryQty,
          totalPanelWattage: panelWattage,
          panelQuantity: panelQty,
          inverterSizeW: _selectedInverter?.wattage ?? _design!.inverterSizeW,
          chargeControllerAmps: _design!.chargeControllerAmps,
          wireSizeMm2: _design!.wireSizeMm2,
        );
      });
    }

    Component? _selectedBattery;

    @override
    Widget build(BuildContext context) {
      if (_isLoading) {
        return const Center(child: CircularProgressIndicator());
      }

      if (_gadgets.isEmpty) {
        return const Center(
          child: Text('Add gadgets first to see your solar design'),
        );
      }

      return SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // System summary
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'System Summary',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text('Daily energy need: ${_design?.totalDailyWh.toStringAsFixed(0)} Wh/day'),
                    Text('Total appliance power: ${_design?.totalAppliancePowerW.toStringAsFixed(0)} W'),
                    Text('System voltage: ${_design?.systemVoltage}V'),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _calculate,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Recalculate Design'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Component selection dropdowns
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Choose Components',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    // Panel dropdown
                    DropdownButtonFormField<Component>(
                      value: _selectedPanel,
                      items: _panels.map((p) {
                        return DropdownMenuItem(
                          value: p,
                          child: Text(p.dropdownLabel),
                        );
                      }).toList(),
                      onChanged: (p) {
                        setState(() => _selectedPanel = p);
                        _recalculateWithOverrides();
                      },
                      decoration: const InputDecoration(
                        labelText: 'Solar Panel',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Panel quantity override
                    Row(
                      children: [
                        const Text('Panel Qty: '),
                        Expanded(
                          child: TextField(
                            controller: TextEditingController(
                              text: _overridePanelQty?.toString() ?? _design?.panelQuantity.toString() ?? '1',
                            ),
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                            onChanged: (v) {
                              setState(() => _overridePanelQty = int.tryParse(v));
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Inverter dropdown
                    DropdownButtonFormField<Component>(
                      value: _selectedInverter,
                      items: _inverters.map((inv) {
                        return DropdownMenuItem(
                          value: inv,
                          child: Text(inv.dropdownLabel),
                        );
                      }).toList(),
                      onChanged: (inv) {
                        setState(() => _selectedInverter = inv);
                        _recalculateWithOverrides();
                      },
                      decoration: const InputDecoration(
                        labelText: 'Inverter',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Battery dropdown (simple)
                    FutureBuilder<List<Component>>(
                      future: db.getComponentsByType('battery'),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) return const SizedBox.shrink();
                        final batteries = snapshot.data!;
                        return DropdownButtonFormField<Component>(
                          value: _selectedBattery,
                          items: batteries.map((b) {
                            return DropdownMenuItem(
                              value: b,
                              child: Text(b.dropdownLabel),
                            );
                          }).toList(),
                          onChanged: (b) {
                            setState(() => _selectedBattery = b);
                            _recalculateWithOverrides();
                          },
                          decoration: const InputDecoration(
                            labelText: 'Battery',
                            border: OutlineInputBorder(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 8),

                    Row(
                      children: [
                        const Text('Battery Qty: '),
                        Expanded(
                          child: TextField(
                            controller: TextEditingController(
                              text: _overrideBatteryQty?.toString() ??
                                  _design?.batteryQuantity.toString() ??
                                  '1',
                            ),
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                            onChanged: (v) {
                              setState(() => _overrideBatteryQty = int.tryParse(v));
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Design results
            if (_design != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Recommended System Design',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      _resultRow(
                        'Solar Panels',
                        '${_selectedPanel?.summary ?? '—'} × ${_design?.panelQuantity ?? 0}',
                      ),
                      _resultRow('Total Panel Wattage', '${_design?.totalPanelWattage.toStringAsFixed(0)} W'),
                      _resultRow('Inverter', _selectedInverter?.summary ?? '—'),
                      _resultRow('Inverter Size', '${_design?.inverterSizeW.toStringAsFixed(0)} W'),
                      _resultRow(
                        'Battery Bank',
                        '${_design?.batteryAh.toStringAsFixed(0)} Ah × '
                        '${_design?.batteryQuantity ?? 0}',
                      ),
                      _resultRow('Charge Controller', '${_design?.chargeControllerAmps.toStringAsFixed(0)} A'),
                      _resultRow('Wire Size', '${_design?.wireSizeMm2.toStringAsFixed(1)} mm²'),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.receipt_long),
                          label: const Text('Generate Quotation'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      );
    }

    Widget _resultRow(String label, String value) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 16)),
            Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      );
    }

    @override
    void dispose() {
      db.close();
      super.dispose();
    }
  }

  // ============================================================
  // COMPONENTS SCREEN - View/edit component catalog
  // ============================================================
  class ComponentsScreen extends StatefulWidget {
    const ComponentsScreen({super.key});

    @override
    State<ComponentsScreen> createState() => _ComponentsScreenState();
  }

  class _ComponentsScreenState extends State<ComponentsScreen> {
    final db = DatabaseHelper();
    List<Component> _components = [];
    bool _isLoading = true;

    @override
    void initState() {
      super.initState();
      _loadComponents();
    }

    Future<void> _loadComponents() async {
      // Load all types by querying each separately then combining
      final types = ['panel', 'inverter', 'battery', 'charge_controller'];
      final all = <Component>[];
      for (final type in types) {
        final list = await db.getComponentsByType(type);
        all.addAll(list);
      }
      setState(() {
        _components = all;
        _isLoading = false;
      });
    }

    @override
    Widget build(BuildContext context) {
      if (_isLoading) {
        return const Center(child: CircularProgressIndicator());
      }

      return ListView.builder(
        itemCount: _components.length,
        itemBuilder: (context, index) {
          final c = _components[index];
          return ListTile(
            title: Text(c.dropdownLabel),
            subtitle: Text('Type: ${c.type} • Active: ${c.isActive ? 'Yes' : 'No'}'),
            trailing: Switch(
              value: c.isActive,
              onChanged: (val) async {
                await db.updateComponent(c.copyWith(isActive: val));
                await _loadComponents();
              },
            ),
          );
        },
      );
    }

    @override
    void dispose() {
      db.close();
      super.dispose();
    }
  }
