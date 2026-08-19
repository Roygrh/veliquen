/*
 * Veliquen — Structurizr DSL model.
 *
 * One model, several views. Diagram 1 (system context) is defined here as part of
 * Phase 0 block 1. Diagram 3 (containers) is added in block 2, and diagrams 6, 7 and 10
 * (components and deployment) are added in later phases. They share this model so they
 * cannot contradict one another.
 *
 * Question this file answers today: where does Veliquen sit in Merviquen, and who does
 * it talk to?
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
            /* Containers are added in Phase 0 block 2, deliverable F0-5. */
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
    }

    views {
        systemContext veliquen "SystemContext" "Diagram 1 — where Veliquen sits in Merviquen Financial Group and who it talks to." {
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
        }
    }
}
