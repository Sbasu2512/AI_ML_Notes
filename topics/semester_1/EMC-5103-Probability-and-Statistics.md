# EMC 5103 – Probability and Statistics

Keep the notes organized by the exact module/topic hierarchy below. Distinguish core syllabus coverage from clearly labelled supplementary context. Do not claim that supplementary material is explicitly prescribed by the university.

## Detailed topic breakdown

- [ ] **Part A – Probability theory**

- [x] **1. Events and probability foundations**
  - [x] Random experiments, sample spaces, outcomes, and events.
  - [x] Event operations: union, intersection, complement, mutually exclusive events.
  - [x] Probability axioms and basic consequences.
  - [x] Conditional probability and interpretation.
  - [x] Multiplication rule and chain rule.
  - [x] Law of total probability using partitions of the sample space.
  - [x] Bayes’ rule: derivation, interpretation, prior, likelihood, evidence, posterior.
  - [x] Independence of events; pairwise versus mutual independence.
  - [x] Worked problems using medical testing, reliability, and classification examples.

- [x] **2. Random variables**
  - [x] Definition of a random variable and mapping from outcomes to real numbers.
  - [x] Discrete and continuous random variables.
  - [x] Probability mass function (PMF): properties and calculations.
  - [x] Probability density function (PDF): non-negativity, integration, probability over intervals.
  - [x] Cumulative distribution function (CDF): properties, jumps, continuity, and relation to PMF/PDF.
  - [x] Quantiles and median.
  - [x] Common distributions as supporting examples: Bernoulli, binomial, geometric, Poisson, uniform, exponential, normal.
  - [x] Clearly distinguish required general concepts from distribution examples used to explain them.

- [x] **3. Expectation, variance, and moments**
  - [x] Expected value for discrete and continuous variables.
  - [x] Linearity of expectation.
  - [x] Variance, standard deviation, and computational formulas.
  - [x] Raw and central moments.
  - [x] Covariance and correlation as supporting concepts for multiple variables.
  - [x] Expectation and variance of transformed random variables.
  - [x] Indicator random variables and their usefulness in derivations.
  - [x] Numerical exercises involving PMFs, PDFs, and CDFs.

- [x] **4. Functions of random variables**
  - [x] Distribution of a transformed variable.
  - [x] CDF transformation method.
  - [x] PDF transformation for one-to-one differentiable transformations.
  - [x] Many-to-one transformations and summing/integrating over inverse branches.
  - [x] Transformation of multiple random variables and Jacobian method as supplementary depth.
  - [x] Worked examples such as scaling, shifting, squaring, and sums of independent variables.

- [ ] **5. Multiple random variables**
  - [ ] Joint PMF/PDF and joint CDF.
  - [ ] Marginal distributions by summation/integration.
  - [ ] Conditional distributions and conditional density.
  - [ ] Independence of random variables and factorization of joint distributions.
  - [ ] Conditional expectation and conditional variance as useful supporting ideas.
  - [ ] Covariance, correlation, and interpretation.
  - [ ] Sums of random variables and convolution intuition.
  - [ ] Joint-distribution numerical problems.

- [ ] **6. Inequalities and convergence**
  - [ ] Markov inequality: statement, assumptions, and proof intuition.
  - [ ] Chebyshev inequality: statement, assumptions, and derivation from Markov inequality.
  - [ ] Convergence concepts: almost sure, in probability, in distribution, and in mean as a structured overview.
  - [ ] Relationships and non-relationships among modes of convergence.
  - [ ] Weak Law of Large Numbers (WLLN): statement, assumptions, intuition, and implications.
  - [ ] Central Limit Theorem (CLT): statement, standardized form, interpretation, and practical use.
  - [ ] Sampling distribution intuition and why the CLT matters in statistics and machine learning.
  - [ ] Numerical exercises applying Markov/Chebyshev bounds and CLT approximations.

- [ ] **Part B – Statistical inference**

- [ ] **7. Point estimation**
  - [ ] Population, sample, parameter, statistic, estimator, and estimate.
  - [ ] Sampling distributions and estimator properties.
  - [ ] Bias and unbiasedness.
  - [ ] Consistency and sufficiency as supporting estimator concepts.
  - [ ] Minimum Variance Unbiased Estimator (MVUE): definition and interpretation.
  - [ ] Comparing estimators through bias and variance.
  - [ ] Mean Square Error (MSE): decomposition into variance and squared bias.
  - [ ] Efficiency and relative efficiency.

- [ ] **8. Rao–Cramér (Cramér–Rao) inequality**
  - [ ] Likelihood and score function foundations.
  - [ ] Fisher information and its interpretation.
  - [ ] Cramér–Rao lower bound (CRLB): statement and regularity conditions.
  - [ ] Derive or explain the inequality at an appropriate mathematical level.
  - [ ] Attainment of the bound and efficient estimators.
  - [ ] Worked examples calculating Fisher information and a variance lower bound.
  - [ ] Clarify that the bound applies under specified regularity conditions.

- [ ] **9. Maximum Likelihood Estimation (MLE)**
  - [ ] Likelihood function versus probability of observed data.
  - [ ] Log-likelihood and why it simplifies optimization.
  - [ ] Deriving MLEs by differentiation and checking maxima.
  - [ ] Boundary cases and multiple parameters.
  - [ ] Invariance property of MLE.
  - [ ] Bias, consistency, asymptotic normality, and efficiency as supporting properties.
  - [ ] MLE examples for Bernoulli, binomial, Poisson, and normal models.
  - [ ] Interpret estimates in an applied data-science setting.

- [ ] **10. Confidence intervals**
  - [ ] Point estimate versus interval estimate.
  - [ ] Confidence level and confidence coefficient.
  - [ ] Coverage probability and repeated-sampling interpretation.
  - [ ] Confidence intervals for means and proportions under suitable assumptions.
  - [ ] Known versus unknown variance; role of normal and t distributions as supporting context.
  - [ ] Margin of error and interval width.
  - [ ] Sample-size determination for a target margin of error and confidence level.
  - [ ] Interpretation: avoid saying that a fixed realized interval has a probability equal to its confidence level of containing the fixed parameter.
  - [ ] Worked numerical examples.

- [ ] **11. Testing of hypotheses**
  - [ ] Statistical hypotheses and formulation.
  - [ ] Null hypothesis (H0) and alternative hypothesis (H1).
  - [ ] One-sided and two-sided tests.
  - [ ] Test statistic and reference/null distribution.
  - [ ] Type I and Type II errors; error probabilities.
  - [ ] Significance level and p-value distinction.
  - [ ] Power function, power, and sample-size implications.
  - [ ] Critical region and decision rule.
  - [ ] Neyman–Pearson Lemma: likelihood-ratio framework, statement, and use for most powerful tests in the relevant setting.
  - [ ] Worked hypothesis-testing examples, including interpretation of conclusions.
  - [ ] Discuss practical versus statistical significance as supplementary context.

- [ ] **12. Statistical reasoning for AI and data science**
  - [ ] Probability as a model of uncertainty in data and predictions.
  - [ ] Bayesian updating and probabilistic classification.
  - [ ] Sampling variation, confidence, and uncertainty in model evaluation.
  - [ ] Estimation and hypothesis testing in experiments.
  - [ ] Dataset sampling, distribution shift, and limitations of statistical assumptions.
  - [ ] Clearly mark these as application connections rather than additional official syllabus headings.

## Practical/numerical exercise plan

Prepare fully worked problems for:
- Conditional probability, total probability, Bayes’ rule, and independence.
- PMF/PDF/CDF calculations and expectation/variance.
- Transformations and joint/marginal/conditional distributions.
- Markov and Chebyshev inequalities.
- WLLN and CLT applications.
- Bias, MSE, MVUE, Fisher information, CRLB, and MLE.
- Confidence intervals and sample-size calculations.
- Type I/II errors, power, significance level, and Neyman–Pearson testing.

For every numerical problem, state assumptions, identify the relevant formula, substitute values, show intermediate calculations, and interpret the result.

## Assessment preparation

- Maintain a formula sheet with assumptions and applicability conditions.
- Practice proofs/derivations for Bayes’ rule, expectation identities, inequalities, CLT interpretation, MSE decomposition, CRLB, and MLE invariance.
- Learn to distinguish PMF, PDF, CDF; joint, marginal, conditional; independence and zero correlation; confidence level and p-value; Type I and Type II errors.
- Include conceptual questions as well as calculations.

## Textbooks and references listed in the curriculum

- S. M. Ross, *Introduction to Probability Models*, 9th ed., Academic Press, 2008.
- G. Casella and R. L. Berger, *Statistical Inference*, 2007.
- V. K. Rohatgi and A. K. Md. Ehsanes Saleh, *An Introduction to Probability and Statistics*, 2nd ed., John Wiley, 2009.

## Output quality checklist

The notes must cover all four official blocks: probability foundations and random variables; inequalities and convergence; estimation; confidence intervals and hypothesis testing. Mathematical assumptions and interpretations must be explicit.
