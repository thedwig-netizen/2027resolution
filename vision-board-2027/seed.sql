-- Optional: run after supabase.sql and after replacing YOUR_OWNER_USER_UUID.
-- Run once only.
with owner as (select 'YOUR_OWNER_USER_UUID'::uuid as id),
inserted as (
  insert into public.goals (owner_id, category, title, description, target_date)
  select owner.id, v.category, v.title, v.description, v.target_date::date
  from owner cross join (values
    ('Music','Master the music: Send Me a Rose','I want to record a video of me playing “Send Me a Rose” on Pipa.','2027-12-31'),
    ('Japanese','Reach JLPT N1 Level','Keep building confidence and fluency in Japanese, one study session at a time.','2027-12-31'),
    ('Career','Find a Summer Internship！！！','Explore meaningful opportunities, learn from people in the field, and take the next step in my career.','2027-06-30'),
    ('Skating','Keep growing on the ice','Record my skating journey, practice consistently, and celebrate every improvement.','2027-12-31')
  ) as v(category,title,description,target_date)
  returning id, title, owner_id
)
insert into public.milestones (goal_id, owner_id, title, description, completed, sort_order)
select id, owner_id, 'Build a consistent study rhythm', 'Make space for vocabulary, listening, reading, and review.', true, 0 from inserted where title = 'Reach JLPT N1 Level'
union all
select id, owner_id, 'Explore and apply to opportunities', 'Keep a thoughtful list and send out strong applications.', false, 0 from inserted where title = 'Find a Summer Internship！！！';
