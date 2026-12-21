import 'package:flutter/services.dart';

import '../domain/mcp_guides.dart';

/// The guides the app serves through `guide_read`: Markdown assets in
/// `assets/mcp_guides/`, so an agent always reads the text written for the
/// app version it talks to.
List<McpGuide> cycleScopeGuides({AssetBundle? bundle}) {
  Future<String> load(String id) =>
      (bundle ?? rootBundle).loadString('assets/mcp_guides/$id.md');
  return [
    McpGuide(
      id: 'studies',
      title: 'Setting up a study',
      when:
          'Creating or changing studies: picking the mode, naming the '
          'steps, waiting steps',
      text: () => load('studies'),
    ),
    McpGuide(
      id: 'lines',
      title: 'Modelling a production line',
      when:
          'Building a line from studies: order, stations (parallel, '
          'coupled, count), buffers, conveyors and areas',
      withGuides: const ['studies'],
      text: () => load('lines'),
    ),
  ];
}

McpGuideLibrary cycleScopeGuideLibrary({AssetBundle? bundle}) =>
    McpGuideLibrary(cycleScopeGuides(bundle: bundle));

/// The tools whose first answer reminds the agent of the guide section for
/// its step while that section is unread: tool name → (topic, section).
const Map<String, (String, String)> cycleScopeGuideGates = {
  'set_steps': ('studies', 'Naming steps'),
  'change_study_mode': ('studies', 'Changing a study'),
  'set_station': ('lines', 'Stations'),
  'set_buffer': ('lines', 'Buffers and conveyors'),
  'set_conveyor': ('lines', 'Buffers and conveyors'),
};
