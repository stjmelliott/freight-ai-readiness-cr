require "./spec_helper"

describe FreightAIReadiness do
  it "evaluates all four readiness tiers accurately" do
    foundation = FreightAIReadiness.evaluate_readiness(
      FreightAIReadiness::ReadinessPillars.new(
        FreightAIReadiness::Segment::MotorCarrier, 6, 8, 5, 9, 7
      )
    )
    foundation.total_score.should eq(35)
    foundation.tier.should eq(FreightAIReadiness::ReadinessTier::FoundationFirst)
    foundation.weakest_pillar.should eq("governance_and_human_gates")

    pilot = FreightAIReadiness.evaluate_readiness(
      FreightAIReadiness::ReadinessPillars.new(
        FreightAIReadiness::Segment::FreightBroker, 12, 10, 11, 12, 13
      )
    )
    pilot.total_score.should eq(58)
    pilot.tier.should eq(FreightAIReadiness::ReadinessTier::PilotReady)

    scale = FreightAIReadiness.evaluate_readiness(
      FreightAIReadiness::ReadinessPillars.new(
        FreightAIReadiness::Segment::ThirdPartyLogistics, 16, 15, 17, 14, 16
      )
    )
    scale.total_score.should eq(78)
    scale.tier.should eq(FreightAIReadiness::ReadinessTier::OperationalScale)

    frontier = FreightAIReadiness.evaluate_readiness(
      FreightAIReadiness::ReadinessPillars.new(
        FreightAIReadiness::Segment::ReeferColdChain, 18, 18, 19, 17, 18
      )
    )
    frontier.total_score.should eq(90)
    frontier.tier.should eq(FreightAIReadiness::ReadinessTier::FrontierEnterprise)
  end

  it "rejects out-of-range pillar scores" do
    expect_raises(ArgumentError) do
      FreightAIReadiness.evaluate_readiness(
        FreightAIReadiness::ReadinessPillars.new(
          FreightAIReadiness::Segment::MotorCarrier, 21, 10, 10, 10, 10
        )
      )
    end
  end

  it "computes exact motor carrier default ROI" do
    res = FreightAIReadiness.calculate_roi(
      FreightAIReadiness.default_profile(FreightAIReadiness::Segment::MotorCarrier)
    )
    res.annual_loads.should eq(14400)
    res.annual_dispatch_hours_saved.should eq(1950.0)
    res.annual_dispatch_labor_savings_usd.should eq(76050.0)
    res.annual_detention_recovery_lift_usd.should eq(83116.8)
    res.total_annual_gross_benefit_usd.should eq(159166.8)
    res.net_annual_steady_state_usd.should eq(133166.8)
    res.payback_months.should be > 0.0
    res.payback_months.should be < 6.0
  end

  it "produces positive ROI for every freight segment" do
    FreightAIReadiness::Segment.each do |seg|
      res = FreightAIReadiness.calculate_roi(FreightAIReadiness.default_profile(seg))
      res.segment.should eq(seg)
      res.net_annual_steady_state_usd.should be > 0.0
    end
  end
end
