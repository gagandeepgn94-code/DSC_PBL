// lib/models/unit5_model.dart

class Unit5GraphResult {
  final int totalNodes;
  final int totalEdges;
  final bool isConnected;
  final int numConnectedComponents;
  final double averageDegree;
  final NodeMetricData highestDegreeHub;
  final List<int> degreeSequence;
  final List<NodeMetricData> topNodesByDegree;
  final List<String> cutPoints;
  final List<List<String>> bridges;
  final int biconnectedComponentsCount;
  final List<List<String>> biconnectedComponents;
  final ShortestPathSampleData shortestPathSample;
  final String networkPlotBase64;
  final String blockPlotBase64;
  final String cutPointPlotBase64;
  final HuffmanAnalysisData huffmanEncoding;

  Unit5GraphResult({
    required this.totalNodes,
    required this.totalEdges,
    required this.isConnected,
    required this.numConnectedComponents,
    required this.averageDegree,
    required this.highestDegreeHub,
    required this.degreeSequence,
    required this.topNodesByDegree,
    required this.cutPoints,
    required this.bridges,
    required this.biconnectedComponentsCount,
    required this.biconnectedComponents,
    required this.shortestPathSample,
    required this.networkPlotBase64,
    required this.blockPlotBase64,
    required this.cutPointPlotBase64,
    required this.huffmanEncoding,
  });

  factory Unit5GraphResult.fromJson(Map<String, dynamic> json) {
    return Unit5GraphResult(
      totalNodes: json['total_nodes'] ?? 0,
      totalEdges: json['total_edges'] ?? 0,
      isConnected: json['is_connected'] ?? false,
      numConnectedComponents: json['num_connected_components'] ?? 0,
      averageDegree: (json['average_degree'] as num? ?? 0.0).toDouble(),
      highestDegreeHub: NodeMetricData.fromJson(json['highest_degree_hub'] ?? {}),
      degreeSequence: List<int>.from(json['degree_sequence'] ?? []),
      topNodesByDegree: (json['top_nodes_by_degree'] as List? ?? [])
          .map((e) => NodeMetricData.fromJson(e))
          .toList(),
      cutPoints: List<String>.from(json['cut_points'] ?? []),
      bridges: (json['bridges'] as List? ?? [])
          .map((b) => List<String>.from(b))
          .toList(),
      biconnectedComponentsCount: json['biconnected_components_count'] ?? 0,
      biconnectedComponents: (json['biconnected_components'] as List? ?? [])
          .map((c) => List<String>.from(c))
          .toList(),
      shortestPathSample: ShortestPathSampleData.fromJson(json['shortest_path_sample'] ?? {}),
      networkPlotBase64: json['network_plot_base64'] ?? '',
      blockPlotBase64: json['block_plot_base64'] ?? '',
      cutPointPlotBase64: json['cut_point_plot_base64'] ?? '',
      huffmanEncoding: HuffmanAnalysisData.fromJson(json['huffman_encoding'] ?? {}),
    );
  }
}

class NodeMetricData {
  final String node;
  final String label;
  final String nodeType;
  final int degree;

  NodeMetricData({
    required this.node,
    required this.label,
    required this.nodeType,
    required this.degree,
  });

  factory NodeMetricData.fromJson(Map<String, dynamic> json) {
    return NodeMetricData(
      node: json['node'] ?? '',
      label: json['label'] ?? '',
      nodeType: json['node_type'] ?? '',
      degree: json['degree'] ?? 0,
    );
  }
}

class ShortestPathSampleData {
  final String source;
  final String target;
  final List<String> path;
  final int distance;

  ShortestPathSampleData({
    required this.source,
    required this.target,
    required this.path,
    required this.distance,
  });

  factory ShortestPathSampleData.fromJson(Map<String, dynamic> json) {
    return ShortestPathSampleData(
      source: json['source'] ?? '',
      target: json['target'] ?? '',
      path: List<String>.from(json['path'] ?? []),
      distance: json['distance'] ?? 0,
    );
  }
}

class HuffmanCodeItemData {
  final String bookId;
  final String title;
  final double demandScore;
  final double probability;
  final String prefixCode;
  final int codeLength;

  HuffmanCodeItemData({
    required this.bookId,
    required this.title,
    required this.demandScore,
    required this.probability,
    required this.prefixCode,
    required this.codeLength,
  });

  factory HuffmanCodeItemData.fromJson(Map<String, dynamic> json) {
    return HuffmanCodeItemData(
      bookId: json['book_id'] ?? '',
      title: json['title'] ?? '',
      demandScore: (json['demand_score'] as num? ?? 0.0).toDouble(),
      probability: (json['probability'] as num? ?? 0.0).toDouble(),
      prefixCode: json['prefix_code'] ?? '',
      codeLength: json['code_length'] ?? 0,
    );
  }
}

class HuffmanAnalysisData {
  final List<HuffmanCodeItemData> codes;
  final double averageCodeLength;
  final double entropy;
  final double compressionEfficiencyPercent;
  final bool isPrefixFree;
  final String proof;

  HuffmanAnalysisData({
    required this.codes,
    required this.averageCodeLength,
    required this.entropy,
    required this.compressionEfficiencyPercent,
    required this.isPrefixFree,
    required this.proof,
  });

  factory HuffmanAnalysisData.fromJson(Map<String, dynamic> json) {
    return HuffmanAnalysisData(
      codes: (json['codes'] as List? ?? [])
          .map((e) => HuffmanCodeItemData.fromJson(e))
          .toList(),
      averageCodeLength: (json['average_code_length'] as num? ?? 0.0).toDouble(),
      entropy: (json['entropy'] as num? ?? 0.0).toDouble(),
      compressionEfficiencyPercent: (json['compression_efficiency_percent'] as num? ?? 0.0).toDouble(),
      isPrefixFree: json['is_prefix_free'] ?? false,
      proof: json['proof'] ?? '',
    );
  }
}
