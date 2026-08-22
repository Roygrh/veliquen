/*
 * Veliquen — Structurizr DSL model.
 *
 * One model, several views. Diagram 1 (system context) was defined here in Phase 0 block 1.
 * Diagram 3 (containers) was added in Phase 0 block 2 sub-step 2b. Diagrams 6, 7 and 10
 * (components and deployment) are added in later phases. They share this model so they
 * cannot contradict one another.
 *
 * Questions this file answers today: where does Veliquen sit in Merviquen and who does it
 * talk to; and what are the two services made of, what stores what, and what crosses
 * between them.
 *
 * Container-to-context mapping is in architecture/context-map.md. The A-to-B edges are
 * specified in architecture/service-contract.md and architecture/event-schemas.md.
 */

workspace "Veliquen" "Regulatory data discovery, control and evidence platform for Merviquen Financial Group." {

    model {
        riskAnalyst = person "Risk Analyst" "Prepares regulatory returns and committee packs. Needs to find the authoritative dataset and defend where a figure came from." "Internal"
        complianceOfficer = person "Compliance Officer" "Demonstrates that access to regulated data was controlled, justified and recorded." "Internal"
        closeOwner = person "Close Owner" "Runs, validates and approves the period batch, and promotes a run to official figure." "Internal"
        platformEngineer = person "Platform Engineer" "Operates the platform, observes it and controls its cost." "Internal"
        externalAuditor = person "External Auditor" "Reproduces a reported figure and takes away verifiable evidence." "External"

        veliquen = softwareSystem "Veliquen" "Catalogues regulated data assets, makes them discoverable and retrievable, governs access to them, and captures reproducible evidence for every reported figure." {
            tags "Veliquen"

            /*
             * Containers, added in Phase 0 block 2 sub-step 2b as diagram 3.
             * Every container maps to bounded contexts or read models already written in
             * architecture/context-map.md. Nothing here introduces a part the context map
             * or the aggregate model does not name.
             */

            discoveryApi = container "Discovery API" "Service A. Hosts the Catalog and Export bounded contexts and their 14 product endpoints. Serves the search read model and the document corpus read side." "Application" {
                tags "ServiceA"
            }
            discoveryStore = container "Discovery Store" "Relational store for the Dataset aggregate with its versions, the Export aggregate and its immutable manifests, and Service A's audit outbox." "Relational database" {
                tags "Database"
            }
            searchIndex = container "Search Index" "The search read model and the document corpus read side. A projection: it owns no aggregate and is rebuildable from its upstream contexts." "Search index" {
                tags "ReadModel"
            }
            exportPayloadStore = container "Export Payload Store" "Export payloads. Expirable after 14 days by default and regenerable from the pinned snapshot; the manifest lives in the Discovery Store and is permanent." "Object storage" {
                tags "Store"
            }

            controlApi = container "Control API" "Service B. Hosts the Ingestion, Calculation and Governance bounded contexts, their 15 product endpoints, and the ingestion adapters for all 23 source systems." "Application" {
                tags "ServiceB"
            }
            controlStore = container "Control Store" "Relational store for staging batches, snapshots, corpus documents, runs, official figures, governance requests, grants, hiding decisions, the audit chains, the policy version reference data, and Service B's event outbox." "Relational database" {
                tags "Database"
            }

            eventBroker = container "Event Broker" "Carries the outbox of each service to the other. At-least-once delivery, partitioned by aggregate identifier." "Message broker" {
                tags "Broker"
            }
        }

        coreBanking = softwareSystem "Core Banking Ledger" "Loans and deposits. Daily position delivery inside the evening close window." "SourceSystem"
        tradingBook = softwareSystem "Trading Book Position Keeper" "Trading positions, delivered daily." "SourceSystem"
        marketData = softwareSystem "Market Data Vendors" "Prices, curves and credit spreads from two external vendors." "SourceSystem"
        custodian = softwareSystem "Custodian and Fund Accounting" "Asset management holdings and NAV." "SourceSystem"
        insuranceAdmin = softwareSystem "Insurance Policy Administration" "Policies and reserves, monthly." "SourceSystem"
        referenceData = softwareSystem "Reference Data Masters" "Counterparty, instrument and FX reference data." "SourceSystem"
        calcEngines = softwareSystem "Calculation Engines" "Regulatory capital, CECL allowance and credit rating engines. Produce the components of reported figures." "SourceSystem"
        generalLedger = softwareSystem "General Ledger and Treasury" "Balances and cashflows." "SourceSystem"
        documentSources = softwareSystem "Document Repositories" "Policies, audit findings, committee packs, model documentation and prior regulatory submissions." "SourceSystem"

        identityProvider = softwareSystem "Corporate Identity Provider" "Authenticates internal staff and issues tokens. Supplies roles and entitlements." "Platform"
        observability = softwareSystem "Observability Platform" "Receives structured logs, distributed traces and metrics." "Platform"
        secretsManager = softwareSystem "Secrets Manager" "Supplies credentials and keys at runtime." "Platform"

        ocps = softwareSystem "OCPS Submission Portal" "The consolidated prudential supervisor's channel for periodic returns. Receives what Merviquen reports." "Regulator"

        riskAnalyst -> veliquen "Searches the catalog and corpus, inspects lineage, requests exports"
        complianceOfficer -> veliquen "Reviews access history, approves time-boxed grants, reviews hiding exceptions"
        closeOwner -> veliquen "Ingests batches, orchestrates runs, promotes a run to official figure"
        platformEngineer -> veliquen "Operates, observes and tunes"
        externalAuditor -> veliquen "Reproduces reported figures, downloads evidence, verifies the audit chain"

        coreBanking -> veliquen "Delivers daily position data inside the close window"
        tradingBook -> veliquen "Delivers daily position data inside the close window"
        marketData -> veliquen "Delivers prices, curves and spreads"
        custodian -> veliquen "Delivers holdings and NAV"
        insuranceAdmin -> veliquen "Delivers policy and reserve data monthly"
        referenceData -> veliquen "Delivers counterparty, instrument and FX reference data"
        calcEngines -> veliquen "Deliver calculated components of reported figures"
        generalLedger -> veliquen "Delivers balances and cashflows"
        documentSources -> veliquen "Deliver documents for indexing"

        veliquen -> identityProvider "Verifies tokens and reads entitlements"
        veliquen -> observability "Emits logs, traces and metrics"
        veliquen -> secretsManager "Reads credentials at startup"

        riskAnalyst -> ocps "Submits periodic returns, supported by evidence from Veliquen"
        externalAuditor -> ocps "Relies on the same reported figures when forming an opinion"

        /*
         * Container-level relationships, added with diagram 3.
         * The system-level relationships above are left untouched: they are what the
         * system context view renders, and diagram 1 does not change.
         */

        riskAnalyst -> discoveryApi "Searches the catalog and corpus, inspects lineage, requests exports"
        externalAuditor -> discoveryApi "Downloads evidence exports and their manifests"
        externalAuditor -> controlApi "Reproduces reported figures, verifies the audit chain"
        complianceOfficer -> controlApi "Reviews access history, approves grants, reviews the hiding exception register"
        closeOwner -> controlApi "Ingests batches, orchestrates runs, promotes a run to official figure"
        platformEngineer -> discoveryApi "Operates and observes"
        platformEngineer -> controlApi "Operates and observes"

        discoveryApi -> discoveryStore "Reads and writes datasets, exports and manifests" "SQL"
        discoveryApi -> searchIndex "Queries; projects events into it"
        discoveryApi -> exportPayloadStore "Streams payloads in and out with bounded memory"
        discoveryApi -> controlApi "Requests an authorization decision before serving a restricted asset or an export. Synchronous, fail-closed" "HTTPS"
        discoveryApi -> eventBroker "Publishes audit records from its outbox; consumes domain events"

        controlApi -> controlStore "Reads and writes batches, snapshots, runs, governance and the audit chains" "SQL"
        controlApi -> eventBroker "Publishes domain events from its outbox; consumes audit records"

        eventBroker -> discoveryApi "Delivers domain events from Service B"
        eventBroker -> controlApi "Delivers audit records from Service A"

        coreBanking -> controlApi "Delivers daily position data inside the close window"
        tradingBook -> controlApi "Delivers daily position data inside the close window"
        marketData -> controlApi "Delivers prices, curves and spreads"
        custodian -> controlApi "Delivers holdings and NAV"
        insuranceAdmin -> controlApi "Delivers policy and reserve data monthly"
        referenceData -> controlApi "Delivers counterparty, instrument and FX reference data"
        calcEngines -> controlApi "Deliver calculated components of reported figures"
        generalLedger -> controlApi "Delivers balances and cashflows"
        documentSources -> controlApi "Deliver documents for indexing"

        discoveryApi -> identityProvider "Verifies tokens"
        controlApi -> identityProvider "Verifies tokens and reads entitlements"
        discoveryApi -> observability "Emits logs, traces and metrics"
        controlApi -> observability "Emits logs, traces and metrics"
        discoveryApi -> secretsManager "Reads credentials at startup"
        controlApi -> secretsManager "Reads credentials at startup"
    }

    views {
        systemContext veliquen "SystemContext" "Diagram 1 — where Veliquen sits in Merviquen Financial Group and who it talks to." {
            include *
            autolayout lr
        }

        container veliquen "Containers" "Diagram 3 — the containers of Service A and Service B, what stores what, and what crosses between them." {
            include *
            autolayout lr
        }

        styles {
            element "Person" {
                shape person
                background #4a6fa5
                color #ffffff
            }
            element "External" {
                background #8a5a44
            }
            element "Veliquen" {
                background #1f3c5c
                color #ffffff
            }
            element "SourceSystem" {
                background #6b7280
                color #ffffff
            }
            element "Platform" {
                background #4b5563
                color #ffffff
            }
            element "Regulator" {
                background #7c3f58
                color #ffffff
            }
            element "ServiceA" {
                background #4a6fa5
                color #ffffff
            }
            element "ServiceB" {
                background #1f3c5c
                color #ffffff
            }
            element "Database" {
                shape cylinder
                background #5b7f9e
                color #ffffff
            }
            element "Store" {
                shape cylinder
                background #6b7280
                color #ffffff
            }
            element "ReadModel" {
                shape cylinder
                background #8a5a44
                color #ffffff
            }
            element "Broker" {
                shape pipe
                background #7c3f58
                color #ffffff
            }
        }
    }
}
