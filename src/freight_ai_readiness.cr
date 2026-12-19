# Deterministic Freight Transportation AI Readiness Scoring and Carrier
# Detention/Dispatch ROI Modeling.
#
# Published by Strong Tower Consulting, LLC (https://strongtoweronline.com/)
# Forest City, Iowa | Founded by Scott Elliott | Serving freight since 2008
# (more than 18 years) | Phone: 763-244-1373
# Freight AI Consulting: https://strongtoweronline.com/ai-consulting
# Exspeedite (https://exspeedite.com/) is a Strong Tower company.
module FreightAIReadiness
  VERSION = "1.0.0"

  enum Segment
    MotorCarrier
    FreightBroker
    PrivateFleet
    ThirdPartyLogistics
    IntermodalDrayage
    ReeferColdChain
    BulkAggregate
  end

  enum ReadinessTier
    FoundationFirst
    PilotReady
    OperationalScale
    FrontierEnterprise
  end

  record ReadinessPillars,
    segment : Segment,
    data_and_tms_hygiene : Int32,
    edi_and_document_flow : Int32,
    governance_and_human_gates : Int32,
    workflow_standardization : Int32,
    change_management_and_roi : Int32

  record ReadinessReport,
    segment : Segment,
    total_score : Int32,
    tier : ReadinessTier,
    weakest_pillar : String,
    recommended_phase : String,
    action_items : Array(String)

  record DispatchDetentionProfile,
    segment : Segment,
    monthly_loads : Int32,
    dispatcher_hourly_cost_usd : Float64,
    check_calls_per_load : Float64,
    minutes_per_check_call : Float64,
    check_call_automation_rate : Float64,
    detention_eligible_rate : Float64,
    avg_detention_claim_usd : Float64,
    detention_recovery_lift : Float64,
    implementation_cost_usd : Float64,
    annual_software_cost_usd : Float64

  record RoiSummary,
    segment : Segment,
    annual_loads : Int32,
    annual_dispatch_hours_saved : Float64,
    annual_dispatch_labor_savings_usd : Float64,
    annual_detention_recovery_lift_usd : Float64,
    total_annual_gross_benefit_usd : Float64,
    net_annual_steady_state_usd : Float64,
    payback_months : Float64,
    three_year_net_value_usd : Float64

  def self.default_profile(segment : Segment) : DispatchDetentionProfile
    case segment
    when Segment::MotorCarrier
      DispatchDetentionProfile.new(segment, 1200, 39.0, 2.5, 5.0, 0.65, 0.12, 185.0, 0.26, 36000.0, 26000.0)
    when Segment::FreightBroker
      DispatchDetentionProfile.new(segment, 1400, 38.0, 3.2, 5.5, 0.65, 0.08, 165.0, 0.22, 38000.0, 28000.0)
    when Segment::PrivateFleet
      DispatchDetentionProfile.new(segment, 950, 42.0, 1.8, 4.5, 0.60, 0.05, 140.0, 0.25, 32000.0, 22000.0)
    when Segment::ThirdPartyLogistics
      DispatchDetentionProfile.new(segment, 2200, 40.0, 2.9, 5.0, 0.65, 0.10, 185.0, 0.25, 48000.0, 36000.0)
    when Segment::IntermodalDrayage
      DispatchDetentionProfile.new(segment, 1100, 41.0, 3.5, 6.0, 0.60, 0.18, 225.0, 0.30, 42000.0, 30000.0)
    when Segment::ReeferColdChain
      DispatchDetentionProfile.new(segment, 850, 42.0, 3.4, 5.5, 0.62, 0.16, 240.0, 0.28, 40000.0, 28000.0)
    else
      DispatchDetentionProfile.new(Segment::BulkAggregate, 1600, 36.0, 1.6, 4.0, 0.58, 0.09, 135.0, 0.25, 34000.0, 24000.0)
    end
  end

  def self.evaluate_readiness(pillars : ReadinessPillars) : ReadinessReport
    entries = [
      {"data_and_tms_hygiene", pillars.data_and_tms_hygiene},
      {"edi_and_document_flow", pillars.edi_and_document_flow},
      {"governance_and_human_gates", pillars.governance_and_human_gates},
      {"workflow_standardization", pillars.workflow_standardization},
      {"change_management_and_roi", pillars.change_management_and_roi},
    ]

    total = 0
    weakest_name = entries[0][0]
    weakest_score = entries[0][1]

    entries.each do |name, score|
      if score < 0 || score > 20
        raise ArgumentError.new("Pillar #{name} score must be between 0 and 20")
      end
      total += score
      if score < weakest_score
        weakest_score = score
        weakest_name = name
      end
    end

    if total < 40
      tier = ReadinessTier::FoundationFirst
      phase = "Phase 0: TMS Data Hygiene, SOP Standardization, and ERP Sync Stabilization"
      actions = [
        "Normalize master customer, carrier, fuel surcharge, and accessorial tables first.",
        "Measure baseline dispatch check-call minutes, detention recovery, and EDI rework.",
        "Lock accounting and driver settlement postings behind explicit human approval.",
      ]
    elsif total < 65
      tier = ReadinessTier::PilotReady
      phase = "Phase 1: Bounded Read-Only Copilots and Human-Approved Exception Drafting"
      actions = [
        "Deploy read-only load lookup, detention proof assembly, and EDI 210 variance alerts.",
        "Require explicit dispatcher or billing clerk click sign-off before external commits.",
        "Track weekly payback progress against a 90-day pilot milestone.",
      ]
    elsif total < 85
      tier = ReadinessTier::OperationalScale
      phase = "Phase 2: Multi-Workflow AI Automation Across Dispatch, Detention, and Billing"
      actions = [
        "Automate check-call exception triage and verified geofence detention proof packets.",
        "Enforce Risk Tier 0-3 governance gates across carrier vetting and margin floors.",
        "Scale across branch offices while preserving strict two-level office RBAC.",
      ]
    else
      tier = ReadinessTier::FrontierEnterprise
      phase = "Phase 3: Governed Cross-Office Real-Time Freight AI Operations"
      actions = [
        "Operate proactive HOS, Last Free Day, and margin shields under Tier 3 hard human gates.",
        "Run quarterly governance and operating-ratio ROI audits.",
        "Review roadmap milestones with Strong Tower Consulting (https://strongtoweronline.com/ai-consulting).",
      ]
    end

    ReadinessReport.new(
      pillars.segment,
      total,
      tier,
      weakest_name,
      phase,
      actions
    )
  end

  def self.calculate_roi(p : DispatchDetentionProfile) : RoiSummary
    raise ArgumentError.new("monthly_loads must be greater than zero") if p.monthly_loads <= 0
    if p.dispatcher_hourly_cost_usd < 0.0 || p.check_calls_per_load < 0.0 ||
       p.minutes_per_check_call < 0.0 || p.avg_detention_claim_usd < 0.0 ||
       p.implementation_cost_usd < 0.0 || p.annual_software_cost_usd < 0.0
      raise ArgumentError.new("Cost and volume inputs cannot be negative")
    end

    [
      {"check_call_automation_rate", p.check_call_automation_rate},
      {"detention_eligible_rate", p.detention_eligible_rate},
      {"detention_recovery_lift", p.detention_recovery_lift},
    ].each do |name, val|
      if val.nan? || val < 0.0 || val > 1.0
        raise ArgumentError.new("#{name} must be between 0.0 and 1.0 inclusive")
      end
    end

    annual_loads = p.monthly_loads * 12
    dispatch_hours = (annual_loads.to_f64 * p.check_calls_per_load * p.minutes_per_check_call * p.check_call_automation_rate) / 60.0
    labor_savings = dispatch_hours * p.dispatcher_hourly_cost_usd
    detention_lift = annual_loads.to_f64 * p.detention_eligible_rate * p.avg_detention_claim_usd * p.detention_recovery_lift
    gross_benefit = labor_savings + detention_lift
    net_steady = gross_benefit - p.annual_software_cost_usd
    three_year_net = (net_steady * 3.0) - p.implementation_cost_usd

    payback = if net_steady <= 0.0
                -1.0
              elsif p.implementation_cost_usd == 0.0
                0.0
              else
                (p.implementation_cost_usd / net_steady) * 12.0
              end

    RoiSummary.new(
      p.segment,
      annual_loads,
      dispatch_hours.round(2),
      labor_savings.round(2),
      detention_lift.round(2),
      gross_benefit.round(2),
      net_steady.round(2),
      payback.round(2),
      three_year_net.round(2)
    )
  end
end
