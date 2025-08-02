"use client"
import { Input } from "@/components/ui/input"
import { Button } from "@/components/ui/button"
import { useState } from "react"

export default function Dashboard() {
    const [res,setRes]=useState(null)
    return (
        <div>
            
            <Input type="text" id="story" placeholder="Enter your story" />
            <Button onClick={async()=>{
                const story = (document.getElementById("story") as HTMLInputElement)?.value
                console.log(JSON.stringify({story}))
                if (!story) {
                return(
                    <div>
                        <p>Please enter a story</p>
                    </div>
                )
                }
                 const response=await fetch("/api/dashboard", {
                    method: "POST",
                    body: JSON.stringify({story}),
                    headers: {
                        "Content-Type": "application/json"
                    }
                })
                const data=await response.json()
                setRes(data.story)
            }}>Submit</Button>
            {res && <div>{res}</div>}
        </div>
    )
}