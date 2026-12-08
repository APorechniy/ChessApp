import React from "react";
import { Wrapper } from "./styled";

import { TabsSwitcher, type Tab } from "../../atoms/TabsSwitcher";
import { StudentsForm } from "./StudentsForm";
import { CoachesForm } from "./CoachesForm";
import { useAppSelector } from "store/store";
import { CurrentUserForm } from "./CurrentUserForm";

const tabs: Tab[] = [
    {
        id: "students",
        title: "Студенты",
        content: <StudentsForm />
    },
    {
        id: "coaches",
        title: "Тренеры",
        content: <CoachesForm />
    },
]

export const ReportsForm = () => {
    const { currentUser } = useAppSelector(({ users }) => users)
    return (
        <Wrapper>
            {
                Boolean(currentUser && (currentUser.role === "admin" || currentUser.role === "coach"))
                &&
                <TabsSwitcher
                    tabs={tabs}
                    align="center"
                />
            }
            {
                Boolean(currentUser && currentUser.role === "student")
                &&
                <CurrentUserForm />
            }
        </Wrapper>
    )
}