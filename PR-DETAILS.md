## Overview

This PR introduces two core smart contracts that enable the Second Brain Memory Weaver system - a decentralized knowledge management platform built on the Stacks blockchain. These contracts transform scattered information into coherent, queryable narrative structures.

## Changes

### New Contracts

#### 1. Narrative Graph Assembler (`narrative-graph-assembler.clar`)
**Lines of Code:** 348

A smart contract that constructs storyline graphs from disparate information sources (notes, emails, bookmarks). It creates semantic connections between content nodes and builds a rich graph structure representing how ideas flow over time.

**Key Features:**
- Node creation with metadata (type, content, timestamp, tags)
- Weighted directional links between nodes (0-100 scale)
- Owner-based access control for private narratives
- Soft deletion with deactivation mechanism
- Statistical tracking of node relationships
- Support for multiple node types: note, email, bookmark, task, idea

**Data Structures:**
- `narrative-nodes`: Store content with full metadata
- `node-links`: Weighted connections between nodes
- `node-stats`: Track incoming/outgoing link counts
- `owner-nodes`: Index for efficient user queries

**Public Functions:**
- `add-node`: Create new narrative nodes
- `link-nodes`: Connect nodes with relationship weights
- `update-node-content`: Modify existing node content
- `add-node-tags`: Update node tagging
- `deactivate-node`: Soft delete nodes
- `deactivate-link`: Remove connections

**Read-Only Functions:**
- `get-node`: Retrieve node details
- `get-link`: Get link information
- `get-node-stats`: View relationship statistics
- `get-total-nodes`: Get system-wide node count
- `get-contract-info`: View contract metadata

#### 2. Contextual Scene Replayer (`contextual-scene-replayer.clar`)
**Lines of Code:** 401

A smart contract that enables users to record and replay work sessions as coherent scenes with time-skips and contextual summaries. It transforms activity logs into meaningful narrative sequences for context reconstruction.

**Key Features:**
- Work session management with lifecycle tracking
- Activity logging with detailed context
- Scene summary generation with key moments
- Configurable replay settings with time-skip factors
- Session duration calculation
- Multi-activity type support: coding, research, meeting, writing, debugging, review

**Data Structures:**
- `sessions`: Store work sessions with metadata
- `activities`: Record individual activities within sessions
- `scene-summaries`: Compressed session representations
- `replay-configs`: User-defined replay preferences
- `session-activities`: Index activities by session

**Public Functions:**
- `create-session`: Start new work session
- `add-activity`: Log activity to session
- `end-session`: Complete and close session
- `generate-summary`: Create scene summary
- `configure-replay`: Set replay preferences
- `replay-session`: Initiate session replay

**Read-Only Functions:**
- `get-session`: Retrieve session details
- `get-activity`: View activity information
- `get-summary`: Get scene summary
- `get-replay-config`: View replay settings
- `get-session-duration`: Calculate session length
- `check-ownership`: Verify session ownership
- `get-total-sessions`: System-wide session count

## Technical Implementation

### Smart Contract Architecture
- **Language:** Clarity (Stacks blockchain)
- **No Cross-Contract Calls:** Each contract operates independently
- **No Traits:** Self-contained implementations
- **Access Control:** Principal-based ownership verification
- **Timestamps:** Using `stacks-block-height` for temporal tracking

### Data Validation
Both contracts implement comprehensive input validation:
- Type checking for all enumerated values
- Length validation for strings and lists
- Range validation for numerical inputs (e.g., weight 0-100, time-skip 1-100)
- Ownership verification for mutations
- Existence checks before operations

### Error Handling
Custom error codes for clear debugging:
- Narrative Graph Assembler: `u100-u108`
- Contextual Scene Replayer: `u200-u208`

### Storage Patterns
- Maps for primary data storage
- Index maps for efficient queries
- Counter variables for ID generation
- Statistical aggregations for analytics

## Testing

Both contracts pass `clarinet check` with only minor warnings about unchecked data (expected for user input).

```
✔ 2 contracts checked
```

## Use Cases

### Knowledge Workers
- Track research sessions across multiple sources
- Build semantic connections between concepts
- Replay work contexts from weeks/months ago

### Writers & Researchers
- Organize research notes into storylines
- Trace idea evolution through citation graphs
- Reconstruct research context for paper writing

### Personal Knowledge Management
- Build a queryable second brain
- Connect notes, bookmarks, and emails semantically
- Preserve mental context across time

## Deployment Considerations

- Contracts are deployment-ready for Stacks devnet/testnet/mainnet
- No external dependencies or trait requirements
- Gas-efficient storage using indexed maps
- Scalable architecture with counter-based IDs

## Future Enhancements

- Off-chain indexing for large narrative graphs
- GraphQL API for complex graph queries
- Machine learning integration for automatic link suggestion
- Browser extension for automatic content capture
- Mobile app for session recording

## Checklist

- [x] Contracts pass `clarinet check`
- [x] Both contracts exceed 150 lines (348 and 401 lines)
- [x] Comprehensive error handling implemented
- [x] Access control on all mutations
- [x] No cross-contract calls or trait usage
- [x] Clean Clarity syntax throughout
- [x] Read-only functions for all data queries
- [x] Unique commit messages for each contract
