COPY (
  WITH parsed AS (
    SELECT
      number,
      title,
      url,
      createdAt::TIMESTAMP AS created_at,
      len(comments) AS comment_count,
      list_transform(labels, lambda l: lower(l.name)) AS label_names,
      left(body, 2500) AS body_excerpt,
      (
        CASE WHEN list_contains(list_transform(labels, lambda l: lower(l.name)), 'reproduced') THEN 3 ELSE 0 END +
        CASE WHEN body ILIKE '%```%' AND (body ILIKE '%SELECT %' OR body ILIKE '%CREATE TABLE%' OR body ILIKE '%COPY %') THEN 3 ELSE 0 END +
        CASE WHEN title ILIKE '%regression%' OR body ILIKE '%regression%' THEN 2 ELSE 0 END +
        CASE WHEN body ILIKE '%INTERNAL Error%' OR body ILIKE '%Assertion%' OR body ILIKE '%Segmentation fault%' THEN 2 ELSE 0 END +
        CASE WHEN len(comments) BETWEEN 0 AND 5 THEN 1 ELSE 0 END
      ) AS signal_score
    FROM read_json_auto('open_issues.json')
  )
  SELECT
    number,
    title,
    url,
    created_at,
    comment_count,
    label_names,
    signal_score,
    body_excerpt
  FROM parsed
  WHERE comment_count <= 10
    AND NOT list_contains(label_names, 'feature')
    AND NOT list_contains(label_names, 'enhancement')
    AND NOT list_contains(label_names, 'discussion')
    AND signal_score >= 3
  ORDER BY signal_score DESC, created_at DESC
  LIMIT 120
) TO 'shortlist.json' (ARRAY true);
