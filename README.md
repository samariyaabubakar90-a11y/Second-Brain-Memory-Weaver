# Second Brain Memory Weaver

A Clarity smart contract system that transforms scattered notes, traces, and digital artifacts into coherent living narratives that can be queried and explored like a story.

## Overview

Second Brain Memory Weaver is a decentralized knowledge management system built on the Stacks blockchain. It provides a framework for capturing, organizing, and retrieving information from various sources (notes, emails, bookmarks) and transforming them into interconnected narrative graphs that preserve context and enable intelligent replay of past work sessions.

## Architecture

The system consists of two primary smart contracts:

### 1. Narrative Graph Assembler (`narrative-graph-assembler.clar`)

The Narrative Graph Assembler constructs storyline graphs from disparate information sources. It creates semantic connections between notes, emails, and bookmarks, building a rich graph structure that represents how ideas and information flow over time.

**Key Features:**
- Store and link notes, emails, and bookmarks as narrative nodes
- Build weighted connections between related content
- Query narrative paths between concepts
- Tag and categorize content for efficient retrieval
- Maintain temporal ordering of information

**Core Capabilities:**
- Add narrative nodes with metadata (type, content, timestamp, tags)
- Create directional links between nodes with relationship weights
- Query nodes by tags, type, or content patterns
- Traverse narrative paths to understand information flow
- Update and manage node metadata

### 2. Contextual Scene Replayer (`contextual-scene-replayer.clar`)

The Contextual Scene Replayer enables users to replay past work sessions as coherent scenes, complete with time-skips and contextual summaries. It transforms raw activity logs into meaningful narrative sequences that help reconstruct mental state and context.

**Key Features:**
- Record work sessions with detailed activity logs
- Generate scene summaries with time-skip information
- Reconstruct context from session history
- Query sessions by date range, tags, or activity type
- Replay sessions with configurable time compression

**Core Capabilities:**
- Create and manage work session records
- Add activities to sessions with timestamps and context
- Generate automatic scene summaries
- Query sessions across time ranges
- Replay sessions with intelligent time-skipping

## Use Cases

### Knowledge Workers
- Track research sessions and connect disparate sources
- Replay past work to recover lost context
- Build narrative connections between projects

### Writers & Researchers
- Organize research notes into coherent storylines
- Trace idea evolution across multiple sources
- Reconstruct research contexts months later

### Personal Knowledge Management
- Build a second brain with semantic connections
- Query your knowledge base like asking a story
- Preserve context across long time horizons

## Technical Details

### Blockchain: Stacks
**Smart Contract Language:** Clarity

### Data Structures
- **Narrative Nodes:** Immutable records of information with metadata
- **Node Links:** Weighted, directional connections between nodes
- **Session Records:** Temporal sequences of activities
- **Scene Summaries:** Compressed representations of work sessions

### Storage Model
- On-chain storage for node metadata and relationships
- Efficient indexing for fast queries
- Principal-based access control for private narratives

## Getting Started

### Prerequisites
```bash
clarinet --version
```

### Installation

1. Clone the repository:
```bash
git clone https://github.com/samariyaabubakar90-a11y/Second-Brain-Memory-Weaver.git
cd Second-Brain-Memory-Weaver
```

2. Check contract syntax:
```bash
clarinet check
```

3. Run tests:
```bash
clarinet test
```

### Contract Deployment

Deploy to devnet for testing:
```bash
clarinet integrate
```

Deploy to testnet:
```bash
clarinet deploy --testnet
```

## Contract Interaction Examples

### Adding a Narrative Node
```clarity
(contract-call? .narrative-graph-assembler add-node
  "note"
  "Understanding smart contract composability"
  (list "blockchain" "clarity" "architecture")
)
```

### Creating Node Links
```clarity
(contract-call? .narrative-graph-assembler link-nodes
  u1  ;; source node id
  u2  ;; target node id
  u75 ;; relationship weight (0-100)
)
```

### Recording a Work Session
```clarity
(contract-call? .contextual-scene-replayer create-session
  "Deep dive into Clarity contracts"
  (list "research" "development")
)
```

### Replaying a Session
```clarity
(contract-call? .contextual-scene-replayer replay-session
  u1  ;; session id
  u10 ;; time-skip factor
)
```

## Development

### Project Structure
```
Second-Brain-Memory-Weaver/
├── contracts/
│   ├── narrative-graph-assembler.clar
│   └── contextual-scene-replayer.clar
├── tests/
│   ├── narrative-graph-assembler.test.ts
│   └── contextual-scene-replayer.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

### Running Tests
```bash
npm test
```

### Checking Contract Syntax
```bash
clarinet check
```

## Roadmap

- [ ] Off-chain indexing for large narrative graphs
- [ ] Advanced semantic search capabilities
- [ ] Machine learning integration for automatic link generation
- [ ] Multi-user collaborative narratives
- [ ] Mobile app for session recording
- [ ] Browser extension for automatic capture

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- Built with [Clarinet](https://github.com/hirosystems/clarinet)
- Powered by [Stacks](https://www.stacks.co/)
- Inspired by the Second Brain methodology

## Contact

Project Repository: [https://github.com/samariyaabubakar90-a11y/Second-Brain-Memory-Weaver](https://github.com/samariyaabubakar90-a11y/Second-Brain-Memory-Weaver)

## Support

For questions and support, please open an issue in the GitHub repository.
