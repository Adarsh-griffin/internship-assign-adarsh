ALTER TABLE leads ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Leads Select Policy" ON leads
FOR SELECT
USING (
  (auth.jwt() ->> 'role' = 'admin')
  OR
  (
    owner = auth.uid()::text
  )
  OR
  (
    owner IN (
      SELECT user_id::text 
      FROM user_teams 
      WHERE team_id IN (
        SELECT team_id 
        FROM user_teams 
        WHERE user_id = auth.uid()
      )
    )
  )
);

CREATE POLICY "Leads Insert Policy" ON leads
FOR INSERT
WITH CHECK (
  (auth.jwt() ->> 'role' = 'admin')
  OR
  (
    owner = auth.uid()::text
  )
);
