# EAI 6403 — Selective Topics in Generative AI

## Syllabus scope

The curriculum covers advanced AI architectures and Generative AI, GAN architectures including DCGAN, advanced VAEs including hierarchical and semi-supervised VAEs, energy-based/diffusion/autoregressive/flow-based models, attention in generative models, GPT architecture and variations, image-to-text and text-to-image generation, prompt engineering, multimodality, ethics, bias and explainability.

## Detailed study checklist

### 1. Introduction to Advanced AI and Generative AI
- [ ] Artificial Intelligence, machine learning and deep learning: relationship and distinctions
- [ ] Generative versus discriminative modelling
- [ ] What generative models learn: data distributions and sampling
- [ ] Conditional and unconditional generation
- [ ] Modalities: text, image, audio, video and structured data
- [ ] Overview and comparison of major generative architectures
- [ ] Training, inference and evaluation workflows

### 2. Generative Adversarial Networks (GANs)
- [ ] GAN architecture: generator, discriminator and latent noise
- [ ] Minimax objective and adversarial training
- [ ] Training loop and gradient flow
- [ ] Distribution matching intuition
- [ ] Common training difficulties: instability, vanishing gradients and mode collapse
- [ ] GAN evaluation and limitations
- [ ] Conditional GANs (supporting architecture)
- [ ] Deep Convolutional GAN (DCGAN): convolutional generator and discriminator
- [ ] DCGAN architectural design principles
- [ ] Training a DCGAN and inspecting generated samples
- [ ] Comparison of GAN and other generative approaches

### 3. Advanced Variational Autoencoders
- [ ] Review of autoencoders and latent-variable models
- [ ] VAE encoder, latent distribution and decoder
- [ ] Reparameterization trick
- [ ] Evidence Lower Bound (ELBO)
- [ ] Reconstruction term and KL-divergence regularization
- [ ] Sampling and conditional generation
- [ ] Hierarchical VAEs: multi-level latent variables
- [ ] Motivation and architecture of hierarchical VAEs
- [ ] Semi-supervised VAEs: labelled and unlabelled data
- [ ] Joint modelling of latent variables and labels
- [ ] Training and evaluating advanced VAEs
- [ ] Limitations and comparison with GANs

### 4. Energy-Based Models
- [ ] Energy functions and assigning scores to configurations
- [ ] Probability distributions induced by energy functions
- [ ] Partition function and normalization challenge
- [ ] Learning objectives and training intuition
- [ ] Sampling and inference challenges
- [ ] Applications, strengths and limitations of energy-based models

### 5. Diffusion Models
- [ ] Core idea of diffusion-based generation
- [ ] Forward noising process
- [ ] Reverse denoising process
- [ ] Noise schedules and timestep conditioning
- [ ] Denoising objective and training intuition
- [ ] Sampling process and inference cost
- [ ] Conditioning and guided generation (supporting detail)
- [ ] Quality, diversity and limitations
- [ ] Comparison with GANs and VAEs

### 6. Autoregressive and Flow-Based Models
- [ ] Autoregressive factorization of joint distributions
- [ ] Next-token/next-element prediction
- [ ] Sampling and generation order
- [ ] Teacher forcing and exposure bias (supporting detail)
- [ ] Normalizing flows: invertible transformations
- [ ] Change-of-variables formula and Jacobian determinant
- [ ] Exact likelihood computation
- [ ] Sampling and density estimation
- [ ] Comparison of autoregressive, flow-based and other generative models

### 7. Attention Mechanisms in Generative Models
- [ ] Motivation for attention
- [ ] Query, key and value representations
- [ ] Scaled dot-product attention
- [ ] Self-attention and cross-attention
- [ ] Multi-head attention
- [ ] Causal/masked attention for generation
- [ ] Positional information
- [ ] How attention supports text, image and multimodal generation

### 8. Generative Pre-trained Transformers (GPT)
- [ ] Transformer architecture overview
- [ ] Decoder-only Transformer design
- [ ] Tokenization and token embeddings
- [ ] Positional embeddings/encodings
- [ ] Masked self-attention and feed-forward layers
- [ ] Pre-training objectives and next-token prediction
- [ ] Language-model training pipeline
- [ ] Fine-tuning and instruction adaptation (supporting detail)
- [ ] In-context learning and prompting
- [ ] GPT architectural variations and design trade-offs
- [ ] Inference, context windows and generation parameters
- [ ] Limitations: hallucination, context limits and reliability

### 9. Application-Specific Generative Architectures
- [ ] Image-to-text generation: task formulation and architecture
- [ ] Visual feature extraction and language decoding
- [ ] Evaluation of image captioning systems
- [ ] Text-to-image generation: conditioning and generation pipeline
- [ ] Text encoders and image generation models
- [ ] Prompt-to-image alignment and evaluation
- [ ] Application-specific architecture choices
- [ ] Failure cases and limitations in generated outputs

### 10. Prompt Engineering
- [ ] What prompts do and how language models interpret them
- [ ] Instruction clarity, context and constraints
- [ ] Zero-shot and few-shot prompting
- [ ] Structured prompts and output-format constraints
- [ ] Iterative prompt refinement
- [ ] Prompting for text, image and multimodal tasks
- [ ] Evaluating prompt effectiveness and reproducibility
- [ ] Prompt injection and security considerations (supplementary detail)

### 11. Multimodality
- [ ] Meaning of multimodal AI
- [ ] Representations for text, images and other modalities
- [ ] Cross-modal alignment and shared embedding spaces
- [ ] Fusion of multimodal information
- [ ] Image-text generation and understanding
- [ ] Multimodal model architecture patterns
- [ ] Evaluation challenges and limitations

### 12. Ethics, Bias and Explainability
- [ ] Sources of bias in training data and model design
- [ ] Bias propagation into generated content
- [ ] Fairness and representation concerns
- [ ] Privacy, consent, copyright and data provenance
- [ ] Misinformation and misuse risks
- [ ] Safety evaluation and responsible deployment
- [ ] Explainability: what can and cannot be explained
- [ ] Interpreting model behaviour and documenting limitations
- [ ] Human oversight and governance

### 13. Advanced Topics and Practical Project
- [ ] Select a generative task and justify the model choice
- [ ] Prepare and document a suitable dataset
- [ ] Implement or fine-tune a selected generative architecture
- [ ] Define evaluation criteria appropriate to the task
- [ ] Compare generated outputs and document failure cases
- [ ] Discuss compute requirements, reproducibility and ethical risks
- [ ] Prepare a project report explaining architecture, experiments and findings

### 14. Consolidation and Exam Preparation
- [ ] Compare GAN, VAE, diffusion, energy-based, autoregressive and flow-based models
- [ ] Derive and explain the main GAN and VAE objectives
- [ ] Explain diffusion forward and reverse processes
- [ ] Explain Transformer attention and GPT generation
- [ ] Compare image-to-text and text-to-image pipelines
- [ ] Prepare case studies covering ethics, bias and explainability


## AI note-generation instructions

Use this checklist as the syllabus boundary. Create comprehensive, postgraduate-level study notes for every checked topic, in the same order.

For each topic:
1. Explain the concept from first principles and define all terminology.
2. Derive important equations step by step; define every symbol and state assumptions.
3. Explain the intuition, architecture or algorithm, with pseudocode where relevant.
4. Include a worked numerical example or a small illustrative example wherever appropriate.
5. Discuss computational complexity, strengths, limitations and common failure modes where applicable.
6. Include practical applications and one realistic case study.
7. Compare closely related methods in a concise table.
8. Add likely examination questions (conceptual, derivation-based and problem-solving) with model answers.
9. End with a short revision summary and key formulas.

Do not skip subtopics. Distinguish established core material from optional enrichment. If a detail is not specified by the syllabus, label it as supplementary rather than claiming it is explicitly prescribed. Use clear diagrams in Mermaid or ASCII when they improve understanding. Cite reliable textbooks or papers for technical claims.

## Curriculum reference

Source: *IIT Patna & IIIT Ranchi Joint Degree M.Tech in AI & DSE Course Curriculum — Autumn 2025*, EAI 6403, printed pages 38–39 (course outline and learning outcomes).
