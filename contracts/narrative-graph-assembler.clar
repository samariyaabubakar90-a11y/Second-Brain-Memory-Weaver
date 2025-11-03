;; Narrative Graph Assembler
;; Builds storyline graphs from notes, emails, and bookmarks

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-node (err u102))
(define-constant err-invalid-weight (err u103))
(define-constant err-node-exists (err u104))
(define-constant err-unauthorized (err u105))
(define-constant err-invalid-type (err u106))
(define-constant err-empty-content (err u107))
(define-constant err-too-many-tags (err u108))

;; Data Variables
(define-data-var node-counter uint u0)
(define-data-var link-counter uint u0)
(define-data-var total-nodes uint u0)
(define-data-var total-links uint u0)

;; Data Maps
;; Store narrative nodes with metadata
(define-map narrative-nodes 
  { node-id: uint }
  {
    owner: principal,
    node-type: (string-ascii 20),
    content: (string-utf8 500),
    timestamp: uint,
    tags: (list 10 (string-ascii 30)),
    active: bool
  }
)

;; Store links between nodes with relationship weights
(define-map node-links
  { link-id: uint }
  {
    source-node: uint,
    target-node: uint,
    weight: uint,
    creator: principal,
    created-at: uint,
    active: bool
  }
)

;; Index nodes by owner for efficient queries
(define-map owner-nodes
  { owner: principal, node-id: uint }
  { exists: bool }
)

;; Index links by source node
(define-map source-links
  { source-node: uint, link-id: uint }
  { exists: bool }
)

;; Index nodes by tag for tag-based queries
(define-map tag-index
  { tag: (string-ascii 30), node-id: uint }
  { exists: bool }
)

;; Store node statistics
(define-map node-stats
  { node-id: uint }
  {
    incoming-links: uint,
    outgoing-links: uint,
    last-modified: uint
  }
)

;; Private Functions

;; Validate node type
(define-private (is-valid-node-type (node-type (string-ascii 20)))
  (or
    (is-eq node-type "note")
    (is-eq node-type "email")
    (is-eq node-type "bookmark")
    (is-eq node-type "task")
    (is-eq node-type "idea")
  )
)

;; Check if node exists and is active
(define-private (node-exists (node-id uint))
  (match (map-get? narrative-nodes { node-id: node-id })
    node-data (get active node-data)
    false
  )
)

;; Check if user owns node
(define-private (is-node-owner (node-id uint) (user principal))
  (match (map-get? narrative-nodes { node-id: node-id })
    node-data (is-eq (get owner node-data) user)
    false
  )
)

;; Get current block height as timestamp
(define-private (get-timestamp)
  stacks-block-height
)

;; Update node statistics
(define-private (update-node-stats (node-id uint) (is-incoming bool))
  (let
    (
      (current-stats (default-to 
        { incoming-links: u0, outgoing-links: u0, last-modified: (get-timestamp) }
        (map-get? node-stats { node-id: node-id })
      ))
    )
    (map-set node-stats
      { node-id: node-id }
      (if is-incoming
        (merge current-stats { 
          incoming-links: (+ (get incoming-links current-stats) u1),
          last-modified: (get-timestamp)
        })
        (merge current-stats { 
          outgoing-links: (+ (get outgoing-links current-stats) u1),
          last-modified: (get-timestamp)
        })
      )
    )
  )
)

;; Public Functions

;; Add a new narrative node
(define-public (add-node 
  (node-type (string-ascii 20))
  (content (string-utf8 500))
  (tags (list 10 (string-ascii 30)))
)
  (let
    (
      (new-node-id (+ (var-get node-counter) u1))
    )
    ;; Validate inputs
    (asserts! (is-valid-node-type node-type) err-invalid-type)
    (asserts! (> (len content) u0) err-empty-content)
    (asserts! (<= (len tags) u10) err-too-many-tags)
    
    ;; Create node
    (map-set narrative-nodes
      { node-id: new-node-id }
      {
        owner: tx-sender,
        node-type: node-type,
        content: content,
        timestamp: (get-timestamp),
        tags: tags,
        active: true
      }
    )
    
    ;; Index by owner
    (map-set owner-nodes
      { owner: tx-sender, node-id: new-node-id }
      { exists: true }
    )
    
    ;; Initialize node stats
    (map-set node-stats
      { node-id: new-node-id }
      { incoming-links: u0, outgoing-links: u0, last-modified: (get-timestamp) }
    )
    
    ;; Update counters
    (var-set node-counter new-node-id)
    (var-set total-nodes (+ (var-get total-nodes) u1))
    
    (ok new-node-id)
  )
)

;; Create a link between two nodes
(define-public (link-nodes
  (source-id uint)
  (target-id uint)
  (weight uint)
)
  (let
    (
      (new-link-id (+ (var-get link-counter) u1))
    )
    ;; Validate inputs
    (asserts! (node-exists source-id) err-not-found)
    (asserts! (node-exists target-id) err-not-found)
    (asserts! (<= weight u100) err-invalid-weight)
    (asserts! (is-node-owner source-id tx-sender) err-unauthorized)
    
    ;; Create link
    (map-set node-links
      { link-id: new-link-id }
      {
        source-node: source-id,
        target-node: target-id,
        weight: weight,
        creator: tx-sender,
        created-at: (get-timestamp),
        active: true
      }
    )
    
    ;; Index by source
    (map-set source-links
      { source-node: source-id, link-id: new-link-id }
      { exists: true }
    )
    
    ;; Update statistics
    (update-node-stats source-id false)
    (update-node-stats target-id true)
    
    ;; Update counters
    (var-set link-counter new-link-id)
    (var-set total-links (+ (var-get total-links) u1))
    
    (ok new-link-id)
  )
)

;; Get node details
(define-read-only (get-node (node-id uint))
  (ok (map-get? narrative-nodes { node-id: node-id }))
)

;; Get link details
(define-read-only (get-link (link-id uint))
  (ok (map-get? node-links { link-id: link-id }))
)

;; Get node statistics
(define-read-only (get-node-stats (node-id uint))
  (ok (map-get? node-stats { node-id: node-id }))
)

;; Check if link exists between nodes
(define-read-only (has-link (source-id uint) (target-id uint))
  (ok (is-some (map-get? source-links { source-node: source-id, link-id: target-id })))
)

;; Get total nodes count
(define-read-only (get-total-nodes)
  (ok (var-get total-nodes))
)

;; Get total links count
(define-read-only (get-total-links)
  (ok (var-get total-links))
)

;; Update node content (owner only)
(define-public (update-node-content
  (node-id uint)
  (new-content (string-utf8 500))
)
  (let
    (
      (node-data (unwrap! (map-get? narrative-nodes { node-id: node-id }) err-not-found))
    )
    (asserts! (is-node-owner node-id tx-sender) err-unauthorized)
    (asserts! (> (len new-content) u0) err-empty-content)
    
    (map-set narrative-nodes
      { node-id: node-id }
      (merge node-data { content: new-content })
    )
    
    (ok true)
  )
)

;; Deactivate node (soft delete)
(define-public (deactivate-node (node-id uint))
  (let
    (
      (node-data (unwrap! (map-get? narrative-nodes { node-id: node-id }) err-not-found))
    )
    (asserts! (is-node-owner node-id tx-sender) err-unauthorized)
    
    (map-set narrative-nodes
      { node-id: node-id }
      (merge node-data { active: false })
    )
    
    (var-set total-nodes (- (var-get total-nodes) u1))
    (ok true)
  )
)

;; Deactivate link
(define-public (deactivate-link (link-id uint))
  (let
    (
      (link-data (unwrap! (map-get? node-links { link-id: link-id }) err-not-found))
    )
    (asserts! (is-eq (get creator link-data) tx-sender) err-unauthorized)
    
    (map-set node-links
      { link-id: link-id }
      (merge link-data { active: false })
    )
    
    (var-set total-links (- (var-get total-links) u1))
    (ok true)
  )
)

;; Add tags to existing node
(define-public (add-node-tags
  (node-id uint)
  (new-tags (list 10 (string-ascii 30)))
)
  (let
    (
      (node-data (unwrap! (map-get? narrative-nodes { node-id: node-id }) err-not-found))
    )
    (asserts! (is-node-owner node-id tx-sender) err-unauthorized)
    
    (map-set narrative-nodes
      { node-id: node-id }
      (merge node-data { tags: new-tags })
    )
    
    (ok true)
  )
)

;; Get contract metadata
(define-read-only (get-contract-info)
  (ok {
    total-nodes: (var-get total-nodes),
    total-links: (var-get total-links),
    node-counter: (var-get node-counter),
    link-counter: (var-get link-counter)
  })
)

