---
title: Anthropic and the art of probing for secrets
description: On 26 December 2026, Cloudflare attributed 84 probes for .env files on my domain to Anthropic. Here's what I saw and why I'm making it public.
publishDate: 2026-12-28T00:00:00Z
tags:
- Cybersecurity
- Artificial Intelligence
---

On 26 December 2026 (UTC), Cloudflare recorded 21 requests for `/.env` on `codex-catalog.niccolum.dev`. Three more filenames stood out in the same report — `/.env.local`, `/.env.dev` and `/.env.prod`. **Exactly 21 times each.**

Cloudflare attributed all 84 requests to Anthropic.

That name is why I'm publishing these screenshots. Anthropic [describes its work](https://www.anthropic.com/company) as "AI research and products that put safety at the frontier". I think the people who put their trust in that promise deserve to see what turned up under Anthropic's name on my domain.

## What I found in Cloudflare

I opened Cloudflare's crawler metrics for my domain `niccolum.dev` and selected the `4xx` tab under *Most crawled paths*. Across all AI crawlers, Cloudflare recorded 119 requests that returned a `4xx` response that day. Four paths on the same subdomain topped the list.

![Cloudflare's unfiltered metrics showing 119 responses in the 4xx range and 21 requests for each of four .env paths](./crawler-metrics-all.png)

Then I selected **Anthropic** in the operator filter. The total dropped from 119 to 90. The counts for those four paths keep the same.

![Cloudflare's metrics filtered to Anthropic showing 90 responses in the 4xx range, including the same 84 requests for .env files](./crawler-metrics-anthropic.png)

That leaves just six requests in the filtered view. Two for the home page of this blog, two for the root of `codex-catalog.niccolum.dev` and two for its sitemap. **The other 93% were for environment files.**

Fortunately, I use `codex-catalog.niccolum.dev` only to serve static assets. All 84 probes returned `4xx` responses. Although Anthropic obtained no confidential information from me, I still feel compelled to accuse and condemn the repeated probing of my domain for exposed credentials.

## Why I call this probing

I can understand a crawler looking for a sitemap. I can even imagine a stray link sending it to `/.env`. However, a stray link is really a poor explanation for four variations of the same filename, covering both development and production, with exactly 21 requests apiece.

An `.env` file can hold database passwords, API keys and other credentials. If I saw that pattern in my logs from an anonymous bot, I'd call it a scan for exposed secrets, even Anthropic, "The world's most safety-focused AI company".

## Why I'm making this public

I condemn this probing whoever was behind it. I never authorised anyone to scan my domain for credentials. If these requests came from Anthropic's systems, I consider it extremely despicable for a company that makes safety central to its public identity to let its software do this to other people's sites.

When Anthropic talks about AI safety, I think about the developer who accidentally leaves a production configuration file accessible for an afternoon. What happens when a crawler tries that particular filename 21 times during the day?
