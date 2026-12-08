-- Complete the African Countries Challenge answer bank with all 54
-- internationally recognized sovereign states in Africa.
-- Existing entries keep their current point values; missing entries are added.
-- Points are illustrative rarity tiers and can be adjusted later.

with country_answers(answer, aliases, points) as (
  values
    ('Algeria', array['People''s Democratic Republic of Algeria', 'Algerian Republic']::text[], 10),
    ('Angola', array['Republic of Angola']::text[], 25),
    ('Benin', array['Republic of Benin']::text[], 50),
    ('Botswana', array['Republic of Botswana']::text[], 50),
    ('Burkina Faso', array['Burkina']::text[], 50),
    ('Burundi', array['Republic of Burundi']::text[], 75),
    ('Cabo Verde', array['Cape Verde', 'Republic of Cabo Verde']::text[], 75),
    ('Cameroon', array['Republic of Cameroon']::text[], 25),
    ('Central African Republic', array['CAR']::text[], 75),
    ('Chad', array['Republic of Chad']::text[], 50),
    ('Comoros', array['Union of the Comoros']::text[], 100),
    ('Republic of the Congo', array['Republic of Congo', 'Congo-Brazzaville', 'Congo']::text[], 50),
    ('Democratic Republic of the Congo', array['DR Congo', 'DRC', 'Congo-Kinshasa', 'Democratic Republic of Congo']::text[], 25),
    ('Côte d''Ivoire', array['Cote d''Ivoire', 'Ivory Coast', 'Republic of Côte d''Ivoire', 'Republic of Cote d''Ivoire']::text[], 25),
    ('Djibouti', array['Republic of Djibouti']::text[], 75),
    ('Egypt', array['Arab Republic of Egypt']::text[], 10),
    ('Equatorial Guinea', array['Republic of Equatorial Guinea']::text[], 75),
    ('Eritrea', array['State of Eritrea']::text[], 75),
    ('Eswatini', array['Swaziland', 'Kingdom of Eswatini']::text[], 75),
    ('Ethiopia', array['Federal Democratic Republic of Ethiopia']::text[], 10),
    ('Gabon', array['Gabonese Republic']::text[], 50),
    ('The Gambia', array['Gambia', 'Republic of The Gambia']::text[], 50),
    ('Ghana', array['Republic of Ghana']::text[], 15),
    ('Guinea', array['Republic of Guinea', 'Guinea-Conakry']::text[], 50),
    ('Guinea-Bissau', array['Republic of Guinea-Bissau']::text[], 75),
    ('Kenya', array['Republic of Kenya']::text[], 25),
    ('Lesotho', array['Kingdom of Lesotho']::text[], 75),
    ('Liberia', array['Republic of Liberia']::text[], 50),
    ('Libya', array['State of Libya']::text[], 25),
    ('Madagascar', array['Republic of Madagascar']::text[], 25),
    ('Malawi', array['Republic of Malawi']::text[], 50),
    ('Mali', array['Republic of Mali']::text[], 25),
    ('Mauritania', array['Islamic Republic of Mauritania']::text[], 50),
    ('Mauritius', array['Republic of Mauritius']::text[], 50),
    ('Morocco', array['Kingdom of Morocco']::text[], 10),
    ('Mozambique', array['Republic of Mozambique']::text[], 25),
    ('Namibia', array['Republic of Namibia']::text[], 25),
    ('Niger', array['Republic of Niger']::text[], 25),
    ('Nigeria', array['Federal Republic of Nigeria']::text[], 10),
    ('Rwanda', array['Republic of Rwanda']::text[], 25),
    ('São Tomé and Príncipe', array['Sao Tome and Principe', 'São Tomé', 'Sao Tome', 'Democratic Republic of São Tomé and Príncipe']::text[], 100),
    ('Senegal', array['Republic of Senegal']::text[], 25),
    ('Seychelles', array['Republic of Seychelles']::text[], 75),
    ('Sierra Leone', array['Republic of Sierra Leone']::text[], 50),
    ('Somalia', array['Federal Republic of Somalia']::text[], 25),
    ('South Africa', array['Republic of South Africa']::text[], 10),
    ('South Sudan', array['Republic of South Sudan']::text[], 50),
    ('Sudan', array['Republic of the Sudan', 'Republic of Sudan']::text[], 10),
    ('Tanzania', array['United Republic of Tanzania']::text[], 10),
    ('Togo', array['Togolese Republic']::text[], 50),
    ('Tunisia', array['Republic of Tunisia']::text[], 10),
    ('Uganda', array['Republic of Uganda']::text[], 10),
    ('Zambia', array['Republic of Zambia']::text[], 25),
    ('Zimbabwe', array['Republic of Zimbabwe']::text[], 25)
)
insert into public.accepted_answers (question_id, answer, aliases, points)
select
  '22222222-2222-4222-8222-222222222222'::uuid,
  c.answer,
  c.aliases,
  c.points
from country_answers c
where exists (
  select 1
  from public.questions q
  where q.id = '22222222-2222-4222-8222-222222222222'::uuid
)
and not exists (
  select 1
  from public.accepted_answers aa
  where aa.question_id = '22222222-2222-4222-8222-222222222222'::uuid
    and regexp_replace(lower(trim(aa.answer)), '[^[:alnum:]]+', '', 'g')
        = regexp_replace(lower(trim(c.answer)), '[^[:alnum:]]+', '', 'g')
);
