# Figuras: o que cada uma mostra e qual script a gera

Todas ficam em `output/cap1/figures/` (formato PNG, 300 dpi). As legendas completas, em inglês, estão dentro de cada figura.

| Figura | Script | Pergunta que ela responde |
|---|---|---|
| ![](../output/cap1/figures/fig1_study_area_map.png) **Fig. 1** Study area | `03_fig1_study_area_map.R` | Onde foram feitas as coletas? |
| ![](../output/cap1/figures/fig2_transect_schematic.png) **Fig. 2** Transect cross-sections | `04_fig2_transect_schematic.R` | Como é cada transecto visto de lado: profundidade, estações e gelo? |
| ![](../output/cap1/figures/fig3_variable_maps.png) **Fig. 3** Variable maps | `05_fig3_variable_maps.R` | Os padrões no mapa se parecem entre as variáveis, inclusive os nutrientes? |
| ![](../output/cap1/figures/fig4_along_transects.png) **Fig. 4** Along-transect gradients | `06_fig4_along_transects.R` | O que muda do lado do gelo (oeste) para o mar aberto (leste)? |
| ![](../output/cap1/figures/fig5_distributions.png) **Fig. 5** Distributions by transect | `07_fig5_distributions.R` | Os transectos são diferentes entre si? |
| ![](../output/cap1/figures/fig6_relationships.png) **Fig. 6** Pairwise relationships | `08_fig6_relationships.R` | A produção de ovos acompanha alguma variável? As explicativas acompanham umas às outras? Sob o gelo sobra nitrato? |
| ![](../output/cap1/figures/fig7_ts_sections.png) **Fig. 7** Temperature and salinity sections | `09_fig7_ts_sections.R` | Onde estão a água polar (EGC) e a água atlântica em cada transecto? |
| ![](../output/cap1/figures/fig8_nutrient_sections.png) **Fig. 8** Nitrate and silicate sections | `12_fig8_nutrient_sections.R` | Onde o fitoplâncton já consumiu os nutrientes da camada superior, e onde eles sobram? |

**Convenções usadas em todas as figuras**
- Cores dos transectos (paleta Okabe-Ito, segura para daltônicos): T1 laranja, T2 azul-céu, T3 verde, T4 lilás.
- T1 é o mais ao sul (~72 °N) e T4 o mais ao norte (~79 °N, Estreito de Fram).
- Distância "0 km" é a estação mais a oeste de cada transecto, isto é, o lado da Groenlândia e do gelo.
- Não há retas ajustadas nem valores de p: esta é a fase **descritiva**.
- Os nutrientes (Figs. 3e–f, 4e–f, 6e–f e 8) são apenas descritos; não entram como variável explicativa da produção de ovos.
