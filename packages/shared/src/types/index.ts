export type Profile = {
  id: string
  nickname: string
  avatar_url: string | null
  onboarding_done: boolean
  created_at: string
}

export type Eliquid = {
  id: string
  name: string
  brand: string
  flavor_tags: string[]
  nicotine_mg: number | null
  image_url: string | null
  created_by: string
  created_at: string
}

export type Review = {
  id: string
  user_id: string
  eliquid_id: string
  rating: 1 | 2 | 3 | 4 | 5
  content: string | null
  image_urls: string[]
  created_at: string
  updated_at: string
}

export type Device = {
  id: string
  user_id: string
  name: string
  brand: string | null
  model: string | null
  image_url: string | null
  coil_changed_at: string | null
  coil_interval_days: number
  notes: string | null
  created_at: string
}

export type ReviewLike = {
  user_id: string
  review_id: string
}
