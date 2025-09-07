;; Drag-and-Drop Smart Contract Creator (No-Code Platform)
;; A decentralized platform for creating smart contracts without coding

(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_INVALID_TEMPLATE (err u101))
(define-constant ERR_INSUFFICIENT_PAYMENT (err u102))
(define-constant ERR_CONTRACT_EXISTS (err u103))
(define-constant ERR_INVALID_COMPONENT (err u104))
(define-constant ERR_DEPLOYMENT_FAILED (err u105))

;; Template categories
(define-constant TEMPLATE_TOKEN u1)
(define-constant TEMPLATE_NFT u2)
(define-constant TEMPLATE_DAO u3)
(define-constant TEMPLATE_DEFI u4)
(define-constant TEMPLATE_MARKETPLACE u5)

;; Component types
(define-constant COMPONENT_FUNCTION u1)
(define-constant COMPONENT_VARIABLE u2)
(define-constant COMPONENT_CONSTANT u3)
(define-constant COMPONENT_MAP u4)
(define-constant COMPONENT_TRAIT u5)

;; Pricing in microSTX
(define-constant BASIC_TEMPLATE_COST u500000)     ;; 0.5 STX
(define-constant PREMIUM_TEMPLATE_COST u2000000)  ;; 2 STX
(define-constant DEPLOYMENT_COST u1000000)        ;; 1 STX per deployment

;; Template definitions
(define-map contract-templates
    uint
    {
        name: (string-ascii 50),
        category: uint,
        description: (string-ascii 200),
        components: (list 20 uint),
        premium: bool,
        creator: principal,
        usage-count: uint,
        rating: uint
    }
)

;; Component definitions
(define-map contract-components
    uint
    {
        name: (string-ascii 50),
        component-type: uint,
        code-template: (string-ascii 1000),
        parameters: (list 10 (string-ascii 50)),
        description: (string-ascii 200),
        gas-cost: uint
    }
)

;; User-created contracts
(define-map user-contracts
    {creator: principal, contract-id: uint}
    {
        name: (string-ascii 50),
        template-id: uint,
        components-used: (list 50 uint),
        parameters: (string-ascii 2000),
        deployed: bool,
        deployment-tx: (optional uint),  ;; Changed from (optional (buff 32)) to (optional uint)
        created-at: uint,
        gas-estimate: uint
    }
)

;; User profiles and subscriptions
(define-map user-profiles
    principal
    {
        subscription-tier: uint,
        contracts-created: uint,
        contracts-deployed: uint,
        credits-remaining: uint,
        expiry-block: uint
    }
)

;; Template marketplace
(define-map template-marketplace
    {seller: principal, template-id: uint}
    {
        price: uint,
        sales-count: uint,
        active: bool
    }
)

;; Contract counters
(define-data-var next-template-id uint u1)
(define-data-var next-component-id uint u1)
(define-data-var next-contract-id uint u1)

;; Platform settings
(define-data-var platform-fee-percentage uint u5) ;; 5%
(define-data-var platform-paused bool false)

;; Create a new contract template
(define-public (create-template 
    (name (string-ascii 50))
    (category uint)
    (description (string-ascii 200))
    (components (list 20 uint))
    (premium bool)
)
    (let 
        (
            (template-id (var-get next-template-id))
            (cost (if premium PREMIUM_TEMPLATE_COST BASIC_TEMPLATE_COST))
        )
        (asserts! (not (var-get platform-paused)) ERR_UNAUTHORIZED)
        (try! (stx-transfer? cost tx-sender CONTRACT_OWNER))
        
        (map-set contract-templates template-id {
            name: name,
            category: category,
            description: description,
            components: components,
            premium: premium,
            creator: tx-sender,
            usage-count: u0,
            rating: u0
        })
        
        (var-set next-template-id (+ template-id u1))
        (ok template-id)
    )
)

;; Create a custom component
(define-public (create-component
    (name (string-ascii 50))
    (component-type uint)
    (code-template (string-ascii 1000))
    (parameters (list 10 (string-ascii 50)))
    (description (string-ascii 200))
    (gas-cost uint)
)
    (let 
        (
            (component-id (var-get next-component-id))
        )
        (asserts! (not (var-get platform-paused)) ERR_UNAUTHORIZED)
        
        (map-set contract-components component-id {
            name: name,
            component-type: component-type,
            code-template: code-template,
            parameters: parameters,
            description: description,
            gas-cost: gas-cost
        })
        
        (var-set next-component-id (+ component-id u1))
        (ok component-id)
    )
)

;; Build a contract using drag-and-drop components
(define-public (build-contract
    (name (string-ascii 50))
    (template-id uint)
    (components-used (list 50 uint))
    (parameters (string-ascii 2000))
)
    (let 
        (
            (contract-id (var-get next-contract-id))
            (template (unwrap! (map-get? contract-templates template-id) ERR_INVALID_TEMPLATE))
            (gas-estimate (calculate-gas-estimate components-used))
            (user-profile (default-to 
                {subscription-tier: u0, contracts-created: u0, contracts-deployed: u0, credits-remaining: u0, expiry-block: u0}
                (map-get? user-profiles tx-sender)
            ))
        )
        (asserts! (not (var-get platform-paused)) ERR_UNAUTHORIZED)
        (asserts! (validate-components components-used) ERR_INVALID_COMPONENT)
        
        ;; Update template usage
        (map-set contract-templates template-id 
            (merge template {usage-count: (+ (get usage-count template) u1)})
        )
        
        ;; Store user contract
        (map-set user-contracts 
            {creator: tx-sender, contract-id: contract-id}
            {
                name: name,
                template-id: template-id,
                components-used: components-used,
                parameters: parameters,
                deployed: false,
                deployment-tx: none,
                created-at: stacks-block-height,
                gas-estimate: gas-estimate
            }
        )
        
        ;; Update user profile
        (map-set user-profiles tx-sender 
            (merge user-profile {contracts-created: (+ (get contracts-created user-profile) u1)})
        )
        
        (var-set next-contract-id (+ contract-id u1))
        (ok {contract-id: contract-id, gas-estimate: gas-estimate})
    )
)

;; Deploy a built contract to the blockchain
(define-public (deploy-contract (contract-id uint))
    (let 
        (
            (contract-data (unwrap! 
                (map-get? user-contracts {creator: tx-sender, contract-id: contract-id}) 
                ERR_INVALID_TEMPLATE
            ))
            (user-profile (unwrap! (map-get? user-profiles tx-sender) ERR_UNAUTHORIZED))
        )
        (asserts! (not (var-get platform-paused)) ERR_UNAUTHORIZED)
        (asserts! (not (get deployed contract-data)) ERR_CONTRACT_EXISTS)
        (try! (stx-transfer? DEPLOYMENT_COST tx-sender CONTRACT_OWNER))
        
        ;; Mark contract as deployed (simplified - in reality would compile and deploy)
        (map-set user-contracts 
            {creator: tx-sender, contract-id: contract-id}
            (merge contract-data {
                deployed: true,
                deployment-tx: (some stacks-block-height)  ;; Fixed: Use stacks-block-height instead of get-block-info?
            })
        )
        
        ;; Update user profile
        (map-set user-profiles tx-sender 
            (merge user-profile {contracts-deployed: (+ (get contracts-deployed user-profile) u1)})
        )
        
        (ok true)
    )
)

;; Purchase a premium template from marketplace
(define-public (purchase-template (seller principal) (template-id uint))
    (let 
        (
            (listing (unwrap! 
                (map-get? template-marketplace {seller: seller, template-id: template-id}) 
                ERR_INVALID_TEMPLATE
            ))
            (template (unwrap! (map-get? contract-templates template-id) ERR_INVALID_TEMPLATE))
            (platform-fee (/ (* (get price listing) (var-get platform-fee-percentage)) u100))
            (seller-amount (- (get price listing) platform-fee))
        )
        (asserts! (get active listing) ERR_INVALID_TEMPLATE)
        
        ;; Transfer payment
        (try! (stx-transfer? seller-amount tx-sender seller))
        (try! (stx-transfer? platform-fee tx-sender CONTRACT_OWNER))
        
        ;; Update sales count
        (map-set template-marketplace 
            {seller: seller, template-id: template-id}
            (merge listing {sales-count: (+ (get sales-count listing) u1)})
        )
        
        (ok true)
    )
)

;; Subscribe to premium features
(define-public (subscribe (tier uint) (duration-blocks uint))
    (let 
        (
            (cost (* tier duration-blocks u1000)) ;; Cost scales with tier and duration
            (expiry-block (+ stacks-block-height duration-blocks))
            (credits (get-tier-credits tier))
        )
        (try! (stx-transfer? cost tx-sender CONTRACT_OWNER))
        
        (map-set user-profiles tx-sender {
            subscription-tier: tier,
            contracts-created: u0,
            contracts-deployed: u0,
            credits-remaining: credits,
            expiry-block: expiry-block
        })
        
        (ok true)
    )
)

;; Get contract information
(define-read-only (get-contract-info (creator principal) (contract-id uint))
    (map-get? user-contracts {creator: creator, contract-id: contract-id})
)

;; Get template information
(define-read-only (get-template-info (template-id uint))
    (map-get? contract-templates template-id)
)

;; Get component information
(define-read-only (get-component-info (component-id uint))
    (map-get? contract-components component-id)
)

;; Get user profile
(define-read-only (get-user-profile (user principal))
    (map-get? user-profiles user)
)

;; List available templates by category
(define-read-only (get-templates-by-category (category uint))
    ;; Simplified - would return filtered list in real implementation
    (ok category)
)

;; Get marketplace listing
(define-read-only (get-marketplace-listing (seller principal) (template-id uint))
    (map-get? template-marketplace {seller: seller, template-id: template-id})
)

;; Helper functions
(define-private (validate-components (components (list 50 uint)))
    ;; Simplified validation - would check component compatibility
    true
)

(define-private (calculate-gas-estimate (components (list 50 uint)))
    ;; Simplified gas calculation
    (fold + components u0)
)

(define-private (get-tier-credits (tier uint))
    (if (is-eq tier u1)
        u10    ;; Basic: 10 credits
        (if (is-eq tier u2)
            u50    ;; Pro: 50 credits
            u200   ;; Enterprise: 200 credits
        )
    )
)

;; Admin functions
(define-public (set-platform-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (var-set platform-fee-percentage new-fee)
        (ok true)
    )
)

(define-public (pause-platform)
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (var-set platform-paused true)
        (ok true)
    )
)

(define-public (unpause-platform)
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (var-set platform-paused false)
        (ok true)
    )
)

(define-public (withdraw-platform-fees (amount uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (stx-transfer? amount (as-contract tx-sender) CONTRACT_OWNER)
    )
)

;; Initialize default templates and components
(define-private (init-default-templates)
    (begin
        ;; Basic Token Template
        (map-set contract-templates u1 {
            name: "Basic Token",
            category: TEMPLATE_TOKEN,
            description: "Simple fungible token with mint/burn functions",
            components: (list u1 u2 u3),
            premium: false,
            creator: CONTRACT_OWNER,
            usage-count: u0,
            rating: u5
        })
        
        ;; NFT Collection Template
        (map-set contract-templates u2 {
            name: "NFT Collection",
            category: TEMPLATE_NFT,
            description: "Complete NFT collection with metadata",
            components: (list u4 u5 u6),
            premium: true,
            creator: CONTRACT_OWNER,
            usage-count: u0,
            rating: u5
        })
        
        true
    )
)

(define-private (init-default-components)
    (begin
        ;; Transfer Function Component
        (map-set contract-components u1 {
            name: "Transfer Function",
            component-type: COMPONENT_FUNCTION,
            code-template: "(define-public (transfer (amount uint) (sender principal) (recipient principal))",
            parameters: (list "amount" "sender" "recipient"),
            description: "Basic transfer functionality",
            gas-cost: u1000
        })
        
        ;; Balance Map Component
        (map-set contract-components u2 {
            name: "Balance Map",
            component-type: COMPONENT_MAP,
            code-template: "(define-map balances principal uint)",
            parameters: (list),
            description: "Store user balances",
            gas-cost: u500
        })
        
        true
    )
)

;; Initialize contract with default data
(begin
    (init-default-templates)
    (init-default-components)
    (var-set next-template-id u3)
    (var-set next-component-id u3)
)