"""Unit economics from the Mac Foundry strategy (sections 8 and 9).

Every function is pure and returns plain numbers or dicts so the strategy's
published tables can be reproduced exactly in tests. Inputs are hypotheses
until replaced with realized proceeds, fees and refunds.
"""
from dataclasses import dataclass

DEFAULT_FEE = 0.15        # Apple Small Business Program, if eligible and enrolled
DEFAULT_REFUND = 0.03     # refund reserve
DEFAULT_VARIABLE = 1.00   # fulfillment, support and maintenance reserve per purchase
DEFAULT_CAC_SHARE = 0.70  # keep 30% of first-purchase contribution
DEFAULT_SUB_VARIABLE = 2.00


def _check_rate(name, value):
    if not 0 <= value < 1:
        raise ValueError(f"{name} must be in [0, 1), got {value}")


def _check_positive(name, value):
    if value <= 0:
        raise ValueError(f"{name} must be positive, got {value}")


def first_purchase_contribution(price, fee=DEFAULT_FEE, refund=DEFAULT_REFUND, variable=DEFAULT_VARIABLE):
    """M0 = P x (1 - f) x (1 - r) - v."""
    _check_positive("price", price)
    _check_rate("fee", fee)
    _check_rate("refund", refund)
    if variable < 0:
        raise ValueError("variable reserve cannot be negative")
    return price * (1 - fee) * (1 - refund) - variable


@dataclass(frozen=True)
class FirstPurchase:
    price: float
    contribution: float
    cac_break_even: float
    cac_target: float
    cpc_target: float


def first_purchase(price, cvr=0.04, fee=DEFAULT_FEE, refund=DEFAULT_REFUND,
                   variable=DEFAULT_VARIABLE, cac_share=DEFAULT_CAC_SHARE):
    """Break-even and target CAC/CPC for one upfront price (section 8)."""
    _check_rate("cvr", cvr)
    _check_rate("cac_share", cac_share)
    m0 = first_purchase_contribution(price, fee, refund, variable)
    target = cac_share * m0
    return FirstPurchase(price, m0, m0, target, cvr * target)


@dataclass(frozen=True)
class ClickScenario:
    clicks: int
    spend: float
    buyers: float
    cac: float
    contribution_after_ads: float
    contribution_per_click: float


def click_scenario(price, cpc, cvr, clicks=1000, incremental_share=1.0, fee=DEFAULT_FEE,
                   refund=DEFAULT_REFUND, variable=DEFAULT_VARIABLE):
    """Contribution after ads for a block of paid clicks.

    incremental_share discounts attributed purchases that would have happened
    anyway; 0.5 means only half the attributed buyers are incremental.
    """
    _check_positive("clicks", clicks)
    if cpc < 0:
        raise ValueError("cpc cannot be negative")
    if not 0 < incremental_share <= 1:
        raise ValueError("incremental_share must be in (0, 1]")
    m0 = first_purchase_contribution(price, fee, refund, variable)
    spend = clicks * cpc
    buyers = clicks * cvr * incremental_share
    cac = spend / buyers if buyers else float("inf")
    contribution = buyers * m0 - spend
    return ClickScenario(clicks, spend, buyers, cac, contribution, contribution / clicks)


def subscription_margin(monthly_price=9.99, fee=DEFAULT_FEE, refund=DEFAULT_REFUND,
                        variable=DEFAULT_SUB_VARIABLE):
    """M_sub = price x (1 - f) x (1 - r) - monthly variable service cost."""
    return first_purchase_contribution(monthly_price, fee, refund, variable)


def subscription_12_month(attach, churn, margin):
    """12-month incremental Plus contribution per Core buyer (section 9)."""
    _check_rate("attach", attach)
    _check_rate("churn", churn)
    if churn == 0:
        return 12 * attach * margin
    return attach * margin * (1 - (1 - churn) ** 12) / churn


@dataclass(frozen=True)
class PortfolioMonth:
    subscribers: float
    core_sales: float
    plus_mrr: float
    gross_revenue: float
    contribution: float
    contribution_without_plus: float


def portfolio_month(month, buyers_per_month=300, core_price=29.99, cac=15.0, attach=0.10,
                    sub_price=9.99, churn=0.08, fee=DEFAULT_FEE, refund=DEFAULT_REFUND,
                    variable=DEFAULT_VARIABLE, sub_variable=DEFAULT_SUB_VARIABLE):
    """Portfolio illustration (section 9). month=None gives the long-run steady state.

    Each month adds buyers x attach subscribers immediately; a fraction `churn`
    of the existing base leaves every month.
    """
    _check_rate("churn", churn)
    new_subs = buyers_per_month * attach
    if month is None:
        if churn == 0:
            raise ValueError("steady state needs churn > 0")
        subs = new_subs / churn
    else:
        if month < 1:
            raise ValueError("month starts at 1")
        subs = sum(new_subs * (1 - churn) ** k for k in range(month))
    core_unit = first_purchase_contribution(core_price, fee, refund, variable) - cac
    core = buyers_per_month * core_unit
    plus = subs * subscription_margin(sub_price, fee, refund, sub_variable)
    core_sales = buyers_per_month * core_price
    mrr = subs * sub_price
    return PortfolioMonth(subs, core_sales, mrr, core_sales + mrr, core + plus, core)


def stop_loss(price, cvr=0.04, multiple=3.0, **kwargs):
    """Spend after which a keyword cluster with zero purchases should pause (section 10)."""
    return multiple * first_purchase(price, cvr, **kwargs).cac_target
